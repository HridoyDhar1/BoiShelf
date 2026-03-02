"""FastAPI Main Application with Async Task Queue Support"""
import logging
from fastapi import FastAPI, HTTPException, Request, Depends
from fastapi.middleware.cors import CORSMiddleware
from contextlib import asynccontextmanager
from datetime import datetime
import uuid
from supabase import create_client, Client
from pydantic import BaseModel
from typing import Optional

# Import async task components
from app.celery_app import celery_app
from app.tasks import (
    generate_audio_task,
    generate_notes_task,
    extract_and_process_task,
)
from app.rate_limiter import (
    limiter,
    rate_limit_exceeded_handler,
    ENDPOINT_LIMITS,
)
from app.monitoring import TaskMonitor
from slowapi.errors import RateLimitExceeded
from app.routes import pdf_routes

# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)

# Initialize Supabase
SUPABASE_URL = "https://your-project.supabase.co"
SUPABASE_KEY = "your-anon-key"
supabase: Client = create_client(SUPABASE_URL, SUPABASE_KEY)


# ============================================================================
# DATA MODELS
# ============================================================================

class AudioGenerationRequest(BaseModel):
    pdf_path: str
    user_id: str


class NotesGenerationRequest(BaseModel):
    pdf_path: str
    user_id: str


class PDFProcessingRequest(BaseModel):
    pdf_path: str
    user_id: str


# ============================================================================
# LIFESPAN EVENTS
# ============================================================================

@asynccontextmanager
async def lifespan(app: FastAPI):
    """Application lifespan with async task queue initialization"""
    logger.info("✓ Application startup")
    logger.info(f"✓ Celery broker: {celery_app.conf.broker_url}")
    logger.info(f"✓ Async task support enabled")
    yield
    logger.info("✓ Application shutdown")


# ============================================================================
# CREATE FASTAPI APP
# ============================================================================

app = FastAPI(
    title="BoiShelf Backend API",
    description="Scalable API with async task processing for PDF operations",
    version="2.0.0",
    lifespan=lifespan
)

# Setup rate limiter
app.state.limiter = limiter
app.add_exception_handler(RateLimitExceeded, rate_limit_exceeded_handler)

# Add CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Include routes
app.include_router(pdf_routes.router)


# ============================================================================
# ROOT & HEALTH ENDPOINTS
# ============================================================================

@app.get("/")
async def root():
    """Root endpoint"""
    return {
        "message": "BoiShelf PDF Processing API",
        "version": "2.0.0",
        "async_tasks": True,
        "docs": "/docs"
    }


@app.get("/health")
async def health():
    """Basic health check"""
    return {"status": "healthy"}


@app.get("/health/detailed")
async def health_detailed():
    """Detailed health check with async queue status"""
    try:
        celery_inspect = celery_app.control.inspect()
        active_workers = celery_inspect.active()
        
        return {
            "status": "healthy",
            "timestamp": datetime.utcnow().isoformat(),
            "celery_workers": len(active_workers) if active_workers else 0,
            "queue_info": TaskMonitor.get_queue_depth(),
        }
    except Exception as e:
        logger.error(f"Health check failed: {e}")
        return {"status": "degraded", "error": str(e)}


# ============================================================================
# ASYNC TASK ENDPOINTS
# ============================================================================

@app.post("/tasks/generate-audio")
@limiter.limit(ENDPOINT_LIMITS.get('generate_audio', "10/hour"))
async def queue_audio_generation(
    request: Request,
    audio_request: AudioGenerationRequest,
):
    """
    Queue audio generation task (returns in <100ms).
    
    Task processes asynchronously in background.
    Status progression: queued → processing → completed/failed
    """
    try:
        logger.info(f"Queuing audio generation for user={audio_request.user_id}")
        
        task_id = str(uuid.uuid4())
        
        # Create task record
        db.collection('tasks').document(task_id).set({
            'user_id': audio_request.user_id,
            'type': 'audio_generation',
            'pdf_path': audio_request.pdf_path,
            'status': 'queued',
            'created_at': firestore.SERVER_TIMESTAMP,
            'updated_at': firestore.SERVER_TIMESTAMP,
        })
        
        # Queue task (returns immediately)
        generate_audio_task.delay(
            pdf_path=audio_request.pdf_path,
            user_id=audio_request.user_id,
            task_id=task_id,
        )
        
        logger.info(f"Audio generation queued: {task_id}")
        
        return {
            'status': 'queued',
            'task_id': task_id,
            'message': 'Audio generation queued. Use task_id to check status.',
        }
        
    except Exception as e:
        logger.error(f"Error queueing audio generation: {e}")
        raise HTTPException(status_code=500, detail=str(e))


@app.post("/tasks/generate-notes")
@limiter.limit(ENDPOINT_LIMITS.get('generate_notes', "10/hour"))
async def queue_notes_generation(
    request: Request,
    notes_request: NotesGenerationRequest,
):
    """
    Queue notes generation task (returns in <100ms).
    """
    try:
        logger.info(f"Queuing notes generation for user={notes_request.user_id}")
        
        task_id = str(uuid.uuid4())
        
        db.collection('tasks').document(task_id).set({
            'user_id': notes_request.user_id,
            'type': 'notes_generation',
            'pdf_path': notes_request.pdf_path,
            'status': 'queued',
            'created_at': firestore.SERVER_TIMESTAMP,
            'updated_at': firestore.SERVER_TIMESTAMP,
        })
        
        generate_notes_task.delay(
            pdf_path=notes_request.pdf_path,
            user_id=notes_request.user_id,
            task_id=task_id,
        )
        
        logger.info(f"Notes generation queued: {task_id}")
        
        return {
            'status': 'queued',
            'task_id': task_id,
            'message': 'Notes generation queued. Use task_id to check status.',
        }
        
    except Exception as e:
        logger.error(f"Error queueing notes generation: {e}")
        raise HTTPException(status_code=500, detail=str(e))


@app.post("/tasks/process-pdf")
@limiter.limit(ENDPOINT_LIMITS.get('process_pdf', "5/hour"))
async def queue_full_pdf_processing(
    request: Request,
    process_request: PDFProcessingRequest,
):
    """
    Queue full PDF processing (extract + audio + notes).
    Returns in <100ms with background processing.
    """
    try:
        logger.info(f"Queuing full PDF processing for user={process_request.user_id}")
        
        task_id = str(uuid.uuid4())
        
        db.collection('tasks').document(task_id).set({
            'user_id': process_request.user_id,
            'type': 'pdf_processing',
            'pdf_path': process_request.pdf_path,
            'status': 'queued',
            'created_at': firestore.SERVER_TIMESTAMP,
            'updated_at': firestore.SERVER_TIMESTAMP,
        })
        
        extract_and_process_task.delay(
            pdf_path=process_request.pdf_path,
            user_id=process_request.user_id,
            task_id=task_id,
        )
        
        logger.info(f"Full PDF processing queued: {task_id}")
        
        return {
            'status': 'queued',
            'task_id': task_id,
            'message': 'PDF processing queued. Use task_id to check status.',
        }
        
    except Exception as e:
        logger.error(f"Error queueing PDF processing: {e}")
        raise HTTPException(status_code=500, detail=str(e))


# ============================================================================
# TASK STATUS ENDPOINTS
# ============================================================================

@app.get("/tasks/{task_id}")
async def get_task_status(task_id: str):
    """
    Get task status and results.
    
    Status values: queued, processing, completed, failed, cancelled
    """
    try:
        doc = db.collection('tasks').document(task_id).get()
        
        if not doc.exists:
            raise HTTPException(status_code=404, detail="Task not found")
        
        task_data = doc.to_dict()
        task_data['task_id'] = task_id
        
        # Format timestamps
        for key in ['created_at', 'started_at', 'completed_at', 'updated_at']:
            if key in task_data and task_data[key]:
                task_data[key] = task_data[key].isoformat()
        
        return task_data
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error fetching task {task_id}: {e}")
        raise HTTPException(status_code=500, detail=str(e))


@app.get("/tasks")
async def list_user_tasks(user_id: str, limit: int = 10):
    """
    List recent tasks for a user.
    """
    try:
        if limit > 100:
            limit = 100
        
        docs = (
            db.collection('tasks')
            .where('user_id', '==', user_id)
            .order_by('created_at', direction=firestore.Query.DESCENDING)
            .limit(limit)
            .stream()
        )
        
        tasks = []
        for doc in docs:
            task_data = doc.to_dict()
            task_data['task_id'] = doc.id
            
            for key in ['created_at', 'started_at', 'completed_at', 'updated_at']:
                if key in task_data and task_data[key]:
                    task_data[key] = task_data[key].isoformat()
            
            tasks.append(task_data)
        
        return {
            'user_id': user_id,
            'task_count': len(tasks),
            'tasks': tasks,
        }
        
    except Exception as e:
        logger.error(f"Error listing tasks for user {user_id}: {e}")
        raise HTTPException(status_code=500, detail=str(e))


# ============================================================================
# MONITORING ENDPOINTS
# ============================================================================

@app.get("/monitoring/stats")
async def get_monitoring_stats(hours: int = 1):
    """Get task processing statistics"""
    try:
        return TaskMonitor.get_task_stats(hours=hours)
    except Exception as e:
        logger.error(f"Error getting monitoring stats: {e}")
        raise HTTPException(status_code=500, detail=str(e))


@app.get("/monitoring/queue")
async def get_queue_status():
    """Get current queue and worker status"""
    try:
        return {
            'queue_depths': TaskMonitor.get_queue_depth(),
            'workers': _get_worker_stats(),
        }
    except Exception as e:
        logger.error(f"Error getting queue status: {e}")
        raise HTTPException(status_code=500, detail=str(e))


def _get_worker_stats():
    """Helper to get Celery worker statistics"""
    try:
        inspect = celery_app.control.inspect()
        stats = {}
        
        active = inspect.active()
        if active:
            for worker, tasks in active.items():
                stats[worker] = {'active_tasks': len(tasks), 'reserved': 0}
        
        reserved = inspect.reserved()
        if reserved:
            for worker, tasks in reserved.items():
                if worker not in stats:
                    stats[worker] = {'active_tasks': 0}
                stats[worker]['reserved'] = len(tasks)
        
        return stats
    except Exception as e:
        logger.error(f"Error getting worker stats: {e}")
        return {}
