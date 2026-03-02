/**
 * k6 Load Test Script for BoiShelf Backend
 * 
 * Tests async task queue system at scale (100 → 1M concurrent users)
 * 
 * Requirements:
 * - k6 (https://k6.io)
 * - Running BoiShelf backend (docker-compose up)
 * 
 * Usage:
 * k6 run load_test.js
 * 
 * Advanced Usage:
 * k6 run --vus 100 --duration 5m load_test.js                    # 100 virtual users for 5 minutes
 * k6 run --vus 10000 --duration 10m load_test.js                 # 10K concurrent users for 10 minutes
 * k6 run --ramp-up 5m --ramp-down 1m --max-vus 100000 load_test.js  # Ramp from 0-100K then down
 * 
 * Outputs:
 * - k6-metrics.json (for detailed analysis)
 * - k6 summary in console
 */

import http from 'k6/http';
import {check, group, sleep} from 'k6';
import {Rate, Trend, Counter, Gauge} from 'k6/metrics';

// Configuration
export const options = {
  // Default: gradual ramp-up test (100 → 10K users)
  stages: [
    {duration: '1m', target: 100},      // Ramp up to 100 users
    {duration: '3m', target: 100},      // Stay at 100 users
    {duration: '2m', target: 1000},     // Ramp up to 1K users
    {duration: '3m', target: 1000},     // Stay at 1K users
    {duration: '2m', target: 10000},    // Ramp up to 10K users
    {duration: '3m', target: 10000},    // Stay at 10K users
    {duration: '2m', target: 0},        // Ramp down to 0
  ],
  
  // Thresholds for pass/fail
  thresholds: {
    http_req_duration: ['p(95)<500', 'p(99)<1000'],      // 95% < 500ms, 99% < 1000ms
    http_req_failed: ['rate<0.1'],                       // Error rate < 10%
    'task_queue_success': ['rate>0.95'],                 // Success rate > 95%
  },
};

// Custom metrics
const successRate = new Rate('task_queue_success');
const taskQueueLatency = new Trend('task_queue_latency_ms');
const taskProcessingTime = new Trend('task_processing_time_ms');
const tasksQueued = new Counter('tasks_queued');
const tasksCompleted = new Counter('tasks_completed');
const tasksFailed = new Counter('tasks_failed');
const queueDepth = new Gauge('queue_depth');

const BASE_URL = 'http://localhost:8000';

export default function() {
  // Check server health
  group('Health Check', function() {
    let res = http.get(`${BASE_URL}/health/detailed`);
    check(res, {
      'health check status 200': (r) => r.status === 200,
      'health check has workers': (r) => r.json('celery_workers') > 0,
    });
  });

  // Test 1: Queue audio generation task
  group('Queue Audio Generation', function() {
    const payload = JSON.stringify({
      pdf_path: `gs://bucket/test-${Math.random()}.pdf`,
      user_id: `user-${Math.floor(__VU / 100)}`,  // Distribute across users
    });

    const params = {
      headers: {
        'Content-Type': 'application/json',
      },
    };

    const res = http.post(`${BASE_URL}/tasks/generate-audio`, payload, params);
    
    const success = check(res, {
      'queue audio status 200': (r) => r.status === 200,
      'queue audio has task_id': (r) => r.json('task_id') !== undefined,
      'queue audio status queued': (r) => r.json('status') === 'queued',
    });

    successRate.add(success);
    tasksQueued.add(1);

    if (res.status === 200) {
      taskQueueLatency.add(res.timings.duration);
      const taskId = res.json('task_id');

      // Poll for task completion
      pollTaskCompletion(taskId);
    } else {
      tasksFailed.add(1);
    }
  });

  // Test 2: Queue notes generation task
  group('Queue Notes Generation', function() {
    const payload = JSON.stringify({
      pdf_path: `gs://bucket/test-${Math.random()}.pdf`,
      user_id: `user-${Math.floor(__VU / 100)}`,
    });

    const params = {
      headers: {
        'Content-Type': 'application/json',
      },
    };

    const res = http.post(`${BASE_URL}/tasks/generate-notes`, payload, params);
    
    const success = check(res, {
      'queue notes status 200': (r) => r.status === 200,
      'queue notes has task_id': (r) => r.json('task_id') !== undefined,
    });

    successRate.add(success);
    tasksQueued.add(1);

    if (res.status === 200) {
      taskQueueLatency.add(res.timings.duration);
    } else {
      tasksFailed.add(1);
    }
  });

  // Test 3: Get task status (polling simulation)
  group('Get Task Status', function() {
    // First create a task
    const payload = JSON.stringify({
      pdf_path: `gs://bucket/test-${Math.random()}.pdf`,
      user_id: `user-${Math.floor(__VU / 100)}`,
    });

    const params = {
      headers: {
        'Content-Type': 'application/json',
      },
    };

    const createRes = http.post(`${BASE_URL}/tasks/generate-audio`, payload, params);
    
    if (createRes.status === 200) {
      const taskId = createRes.json('task_id');

      // Poll status multiple times
      for (let i = 0; i < 3; i++) {
        const statusRes = http.get(`${BASE_URL}/tasks/${taskId}`);
        
        check(statusRes, {
          'get status 200': (r) => r.status === 200,
          'get status has status field': (r) => r.json('status') !== undefined,
        });

        sleep(0.5);  // Poll every 500ms
      }
    }
  });

  // Test 4: List user's tasks
  group('List User Tasks', function() {
    const userId = `user-${Math.floor(__VU / 100)}`;
    const res = http.get(`${BASE_URL}/tasks?user_id=${userId}&limit=10`);

    check(res, {
      'list tasks status 200': (r) => r.status === 200,
      'list tasks has task_count': (r) => r.json('task_count') !== undefined,
      'list tasks has tasks array': (r) => r.json('tasks') !== undefined,
    });
  });

  // Test 5: Get monitoring stats
  group('Get Monitoring Stats', function() {
    const res = http.get(`${BASE_URL}/monitoring/stats?hours=1`);

    check(res, {
      'monitoring stats 200': (r) => r.status === 200,
      'monitoring stats has total_tasks': (r) => r.json('total_tasks') !== undefined,
      'monitoring stats has success_rate': (r) => r.json('success_rate') !== undefined,
    });

    if (res.status === 200) {
      queueDepth.add(res.json('total_tasks'));
    }
  });

  sleep(1);  // Wait 1 second between user iterations
}

/**
 * Poll task status until completion or timeout
 */
function pollTaskCompletion(taskId) {
  const startTime = new Date();
  const maxTimeMs = 120000;  // 2 minute timeout
  let completed = false;

  while (!completed && (new Date() - startTime) < maxTimeMs) {
    const res = http.get(`${BASE_URL}/tasks/${taskId}`);

    if (res.status === 200) {
      const status = res.json('status');

      if (status === 'completed') {
        completed = true;
        tasksCompleted.add(1);
        taskProcessingTime.add((new Date() - startTime));
      } else if (status === 'failed') {
        completed = true;
        tasksFailed.add(1);
      }
    }

    sleep(2);  // Poll every 2 seconds
  }

  if (!completed) {
    tasksFailed.add(1);
  }
}

/**
 * Teardown: Print final summaries
 */
export function teardown(data) {
  console.log('=== LOAD TEST SUMMARY ===');
  console.log(`Total tasks queued: ${tasksQueued.value}`);
  console.log(`Tasks completed: ${tasksCompleted.value}`);
  console.log(`Tasks failed: ${tasksFailed.value}`);
  console.log(`Success rate: ${(successRate.value * 100).toFixed(2)}%`);
  console.log(`Avg queue latency: ${taskQueueLatency.value.toFixed(2)}ms`);
  console.log(`Avg processing time: ${taskProcessingTime.value.toFixed(2)}ms`);
}
