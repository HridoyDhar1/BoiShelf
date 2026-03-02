"""
Celery configuration and initialization for BoiShelf backend.
Configures Redis broker, result backend, and task settings.
"""

from celery import Celery
import os
from datetime import timedelta

# Get configuration from environment or use defaults
broker_url = os.getenv('CELERY_BROKER_URL', 'redis://localhost:6379/0')
result_backend = os.getenv('CELERY_RESULT_BACKEND', 'redis://localhost:6379/1')

# Initialize Celery app
celery_app = Celery(
    'boishelf',
    broker=broker_url,
    backend=result_backend,
)

# Configure Celery
celery_app.conf.update(
    # Serialization
    task_serializer='json',
    accept_content=['json'],
    result_serializer='json',
    
    # Timezone
    timezone='UTC',
    enable_utc=True,
    
    # Task configuration
    task_track_started=True,
    task_time_limit=30 * 60,  # 30 minutes hard limit
    task_soft_time_limit=25 * 60,  # 25 minutes soft limit for cleanup
    
    # Worker configuration
    worker_prefetch_multiplier=1,  # Process one task at a time
    worker_max_tasks_per_child=1000,  # Refresh worker after 1000 tasks
    
    # Task results
    result_expires=3600,  # Keep results for 1 hour
    result_extended=True,  # Include task state in result
    
    # Default queue
    task_default_queue='default',
    task_default_routing_key='default.task',
    task_default_exchange='default',
    task_default_exchange_type='direct',
    
    # Retry policy
    task_autoretry_for=(Exception,),
    task_max_retries=3,
    task_default_retry_delay=60,
)

# Task routes
celery_app.conf.task_routes = {
    'app.tasks.generate_audio_task': {'queue': 'audio'},
    'app.tasks.generate_notes_task': {'queue': 'notes'},
    'app.tasks.extract_and_process_task': {'queue': 'processing'},
}

# Bind app to tasks
celery_app.conf.task_bind = True
