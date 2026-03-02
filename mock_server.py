#!/usr/bin/env python3
"""
Mock FastAPI server for load testing without Docker/Redis dependencies
Simulates the async task queue behavior for testing purposes
"""

from fastapi import FastAPI, HTTPException, Depends
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import Optional, Dict, List
import uuid
import random
import asyncio
from datetime import datetime, timedelta
import json
import logging

# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)

# Initialize FastAPI app
app = FastAPI(title="BoiShelf Mock Server", version="1.0.0")

# Add CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ============================================================================
# DATA MODELS
# ============================================================================

class AudioGenerationRequest(BaseModel):
    pdf_path: str
    user_id: str

class NotesGenerationRequest(BaseModel):
    pdf_path: str
    user_id: str

class TaskResponse(BaseModel):
    task_id: str
    status: str
    user_id: str
    task_type: str
    created_at: str
    queued_at: Optional[str] = None
    started_at: Optional[str] = None
    completed_at: Optional[str] = None
    estimated_completion: Optional[str] = None

class HealthResponse(BaseModel):
    status: str
    timestamp: str
    version: str
    services: Dict[str, str]

class MonitoringStats(BaseModel):
    active_tasks: int
    completed_tasks: int
    failed_tasks: int
    average_processing_time: float
    queue_depth: int
    workers_active: int
    success_rate: float

# ============================================================================
# IN-MEMORY TASK STORAGE (Simulates Database)
# ============================================================================

tasks_db: Dict[str, Dict] = {}
completed_count = 0
failed_count = 0
total_processing_time = 0.0

# ============================================================================
# UTILITY FUNCTIONS
# ============================================================================

def create_task(task_type: str, user_id: str) -> Dict:
    """Create a new task in memory"""
    task_id = str(uuid.uuid4())
    now = datetime.utcnow().isoformat()
    
    # Simulate processing time: 2-5 seconds
    processing_time = random.uniform(2, 5)
    
    task = {
        "task_id": task_id,
        "status": "queued",
        "user_id": user_id,
        "task_type": task_type,
        "created_at": now,
        "queued_at": now,
        "started_at": None,
        "completed_at": None,
        "estimated_completion": (datetime.utcnow() + timedelta(seconds=processing_time)).isoformat(),
        "processing_time": processing_time,
        "progress": 0,
    }
    
    tasks_db[task_id] = task
    logger.info(f"Created {task_type} task {task_id} for user {user_id}")
    return task

async def simulate_task_processing(task_id: str):
    """Simulate async task processing"""
    if task_id not in tasks_db:
        return
    
    task = tasks_db[task_id]
    processing_time = task["processing_time"]
    now = datetime.utcnow().isoformat()
    
    # Mark as started
    task["status"] = "processing"
    task["started_at"] = now
    
    # Simulate random failures (10% failure rate)
    if random.random() < 0.1:
        await asyncio.sleep(processing_time / 2)  # Fail halfway through
        task["status"] = "failed"
        task["completed_at"] = datetime.utcnow().isoformat()
        global failed_count
        failed_count += 1
        logger.warning(f"Task {task_id} failed")
        return
    
    # Simulate processing with progress updates
    steps = 5
    step_duration = processing_time / steps
    
    for step in range(steps):
        await asyncio.sleep(step_duration)
        task["progress"] = int((step + 1) / steps * 100)
    
    # Mark as completed
    task["status"] = "completed"
    task["completed_at"] = datetime.utcnow().isoformat()
    task["progress"] = 100
    
    global completed_count, total_processing_time
    completed_count += 1
    total_processing_time += processing_time
    
    logger.info(f"Task {task_id} completed in {processing_time:.2f}s")

# ============================================================================
# API ENDPOINTS
# ============================================================================

@app.get("/health", response_model=HealthResponse)
async def health_check():
    """Basic health check endpoint"""
    return HealthResponse(
        status="healthy",
        timestamp=datetime.utcnow().isoformat(),
        version="1.0.0",
        services={
            "api": "running",
            "queue": "simulated",
            "database": "in-memory",
        }
    )

@app.get("/health/detailed")
async def health_check_detailed():
    """Detailed health check with service status"""
    return {
        "status": "healthy",
        "timestamp": datetime.utcnow().isoformat(),
        "version": "1.0.0",
        "services": {
            "api": "running",
            "queue": "simulated",
            "database": "in-memory",
            "workers": "active",
        },
        "uptime_seconds": 3600,
        "active_connections": len(tasks_db),
    }

@app.post("/tasks/generate-audio", response_model=TaskResponse)
async def queue_audio_generation(request: AudioGenerationRequest):
    """Queue an audio generation task"""
    task = create_task("audio_generation", request.user_id)
    
    # Start processing asynchronously
    asyncio.create_task(simulate_task_processing(task["task_id"]))
    
    return TaskResponse(**{k: v for k, v in task.items() if k in TaskResponse.__fields__})

@app.post("/tasks/generate-notes", response_model=TaskResponse)
async def queue_notes_generation(request: NotesGenerationRequest):
    """Queue a notes generation task"""
    task = create_task("notes_generation", request.user_id)
    
    # Start processing asynchronously
    asyncio.create_task(simulate_task_processing(task["task_id"]))
    
    return TaskResponse(**{k: v for k, v in task.items() if k in TaskResponse.__fields__})

@app.get("/tasks/{task_id}", response_model=TaskResponse)
async def get_task_status(task_id: str):
    """Get the status of a specific task"""
    if task_id not in tasks_db:
        raise HTTPException(status_code=404, detail=f"Task {task_id} not found")
    
    task = tasks_db[task_id]
    return TaskResponse(**{k: v for k, v in task.items() if k in TaskResponse.__fields__})

@app.get("/tasks")
async def list_user_tasks(user_id: str):
    """List all tasks for a user"""
    user_tasks = [
        TaskResponse(**{k: v for k, v in task.items() if k in TaskResponse.__fields__})
        for task in tasks_db.values()
        if task["user_id"] == user_id
    ]
    return {
        "user_id": user_id,
        "tasks": user_tasks,
        "total": len(user_tasks),
    }

@app.get("/monitoring/stats", response_model=MonitoringStats)
async def get_monitoring_stats():
    """Get current monitoring statistics"""
    active_tasks = sum(
        1 for task in tasks_db.values() 
        if task["status"] in ["queued", "processing"]
    )
    queue_depth = sum(
        1 for task in tasks_db.values() 
        if task["status"] == "queued"
    )
    
    success_rate = (
        completed_count / (completed_count + failed_count) * 100
        if (completed_count + failed_count) > 0
        else 100
    )
    
    avg_time = (
        total_processing_time / completed_count
        if completed_count > 0
        else 0
    )
    
    return MonitoringStats(
        active_tasks=active_tasks,
        completed_tasks=completed_count,
        failed_tasks=failed_count,
        average_processing_time=avg_time,
        queue_depth=queue_depth,
        workers_active=min(4, active_tasks),  # Simulate 4 workers
        success_rate=success_rate,
    )

@app.get("/monitoring/queue")
async def get_queue_depth():
    """Get current queue depth and status"""
    queued = sum(1 for task in tasks_db.values() if task["status"] == "queued")
    processing = sum(1 for task in tasks_db.values() if task["status"] == "processing")
    
    return {
        "queued": queued,
        "processing": processing,
        "total_active": queued + processing,
        "total_tasks": len(tasks_db),
        "completed": completed_count,
        "failed": failed_count,
    }

# ============================================================================
# STARTUP/SHUTDOWN
# ============================================================================

@app.on_event("startup")
async def startup_event():
    """Initialize on startup"""
    logger.info("Mock server started successfully!")
    logger.info("✓ Health check available at http://localhost:8000/health")
    logger.info("✓ Queue audio at POST http://localhost:8000/tasks/generate-audio")
    logger.info("✓ Queue notes at POST http://localhost:8000/tasks/generate-notes")
    logger.info("✓ Check status at GET http://localhost:8000/tasks/{task_id}")
    logger.info("✓ Monitoring at GET http://localhost:8000/monitoring/stats")

@app.on_event("shutdown")
async def shutdown_event():
    """Cleanup on shutdown"""
    logger.info("Mock server shutting down...")
    logger.info(f"Final stats: {completed_count} completed, {failed_count} failed")

if __name__ == "__main__":
    import uvicorn
    logger.info("Starting BoiShelf Mock Server on http://localhost:8000")
    uvicorn.run(
        app,
        host="0.0.0.0",
        port=8000,
        log_level="info",
    )
