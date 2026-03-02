/**
 * k6 Load Test - Advanced Scenarios
 * 
 * Multiple test scenarios for different load patterns:
 * - Ramp Test: Gradual increase to peak load
 * - Spike Test: Sudden spike in traffic
 * - Stress Test: Push system to breaking point
 * - Soak Test: Sustained load for long duration
 * - Volume Test: High throughput test
 * 
 * Usage:
 * k6 run --scenario ramp load_test_scenarios.js
 * k6 run --scenario spike load_test_scenarios.js
 * k6 run --scenario stress load_test_scenarios.js
 */

import http from 'k6/http';
import {check, group, sleep} from 'k6';
import {Rate, Trend, Counter} from 'k6/metrics';

// Metrics
const successRate = new Rate('task_queue_success');
const latency = new Trend('latency');
const tasksQueued = new Counter('tasks_queued');

const BASE_URL = 'http://localhost:8000';

// Scenario: Ramp Test (100 → 100K users over 30 minutes)
export const rampTest = {
  stages: [
    {duration: '2m', target: 100},
    {duration: '3m', target: 100},
    {duration: '3m', target: 1000},
    {duration: '3m', target: 1000},
    {duration: '5m', target: 10000},
    {duration: '5m', target: 10000},
    {duration: '5m', target: 50000},
    {duration: '5m', target: 50000},
    {duration: '5m', target: 100000},
    {duration: '3m', target: 100000},
    {duration: '2m', target: 0},
  ],
  thresholds: {
    http_req_duration: ['p(95)<500', 'p(99)<1000'],
    http_req_failed: ['rate<0.1'],
  },
};

// Scenario: Spike Test (1K users → 100K spike)
export const spikeTest = {
  stages: [
    {duration: '2m', target: 1000},
    {duration: '2m', target: 1000},
    {duration: '1m', target: 100000},      // Sudden spike
    {duration: '3m', target: 100000},      // Stay at peak
    {duration: '1m', target: 1000},        // Drop back
    {duration: '2m', target: 1000},
    {duration: '1m', target: 0},
  ],
  thresholds: {
    http_req_duration: ['p(95)<1000', 'p(99)<2000'],  // Relaxed during spike
    http_req_failed: ['rate<0.2'],
  },
};

// Scenario: Stress Test (push to limits)
export const stressTest = {
  stages: [
    {duration: '2m', target: 10000},
    {duration: '2m', target: 10000},
    {duration: '2m', target: 50000},
    {duration: '2m', target: 50000},
    {duration: '2m', target: 100000},
    {duration: '3m', target: 100000},
    {duration: '2m', target: 200000},     // Stress phase
    {duration: '3m', target: 200000},
    {duration: '2m', target: 0},
  ],
  thresholds: {
    http_req_duration: ['p(95)<2000'],     // Expect degradation
    http_req_failed: ['rate<0.3'],         // Allow higher failure rate
  },
};

// Scenario: Soak Test (sustained load for 2 hours)
export const soakTest = {
  stages: [
    {duration: '10m', target: 10000},      // Ramp up
    {duration: '2h', target: 10000},       // Sustained
    {duration: '5m', target: 0},           // Ramp down
  ],
  thresholds: {
    http_req_duration: ['p(95)<300'],
    http_req_failed: ['rate<0.05'],
  },
};

// Scenario: Volume Test (maximum throughput)
export const volumeTest = {
  stages: [
    {duration: '1m', target: 5000},
    {duration: '2m', target: 5000},         // High concurrent users
    {duration: '1m', target: 0},
  ],
  thresholds: {
    http_req_duration: ['p(95)<200'],       // Focus on latency
    http_req_failed: ['rate<0.01'],
  },
};

// Default: use ramp test
export const options = rampTest;

export default function() {
  // Queue audio generation tasks
  group('Queue Tasks', function() {
    const payload = JSON.stringify({
      pdf_path: `gs://bucket/test-${Math.random()}.pdf`,
      user_id: `user-${Math.floor(__VU / 100)}`,
    });

    const params = {
      headers: {
        'Content-Type': 'application/json',
      },
      timeout: '10s',
    };

    const res = http.post(`${BASE_URL}/tasks/generate-audio`, payload, params);

    const success = check(res, {
      'task queued': (r) => r.status === 200 && r.json('task_id') !== undefined,
    });

    successRate.add(success);
    latency.add(res.timings.duration);
    tasksQueued.add(1);
  });

  // Occasionally check status
  if (Math.random() < 0.2) {  // 20% of requests
    group('Check Status', function() {
      const res = http.get(`${BASE_URL}/monitoring/stats?hours=1`);
      check(res, {
        'stats retrieved': (r) => r.status === 200,
      });
    });
  }

  sleep(1);
}
