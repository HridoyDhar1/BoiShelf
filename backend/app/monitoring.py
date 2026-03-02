"""
Monitoring and logging utilities for Celery tasks.
Tracks task progress and failures in Supabase.
"""

import logging
from datetime import datetime
from supabase import create_client, Client
from celery.signals import task_prerun, task_postrun, task_failure
from typing import Dict, Any

logger = logging.getLogger(__name__)

# Initialize Supabase
SUPABASE_URL = "https://your-project.supabase.co"
SUPABASE_KEY = "your-anon-key"
supabase: Client = create_client(SUPABASE_URL, SUPABASE_KEY)


def log_task_progress(
    task_id: str,
    status: str,
    progress: int = None,
    metadata: Dict[str, Any] = None
) -> None:
    """
    Log task progress to Supabase.
    
    Args:
        task_id: Unique task identifier
        status: Current status (queued, processing, completed, failed)
        progress: Progress percentage (0-100)
        metadata: Additional metadata to store
    """
    try:
        update_dict = {
            'status': status,
            'updated_at': datetime.utcnow().isoformat(),
        }
        
        if progress is not None:
            update_dict['progress'] = progress
        
        if metadata:
            update_dict.update(metadata)
        
        supabase.table('tasks').update(update_dict).eq('id', task_id).execute()
        logger.debug(f"Task progress logged: {task_id} - {status}")
        
    except Exception as e:
        logger.error(f"Error logging task progress: {e}")


def log_task_metric(
    task_name: str,
    duration_seconds: float,
    success: bool,
    metadata: Dict[str, Any] = None
) -> None:
    """
    Log task metrics for monitoring and analytics.
    
    Args:
        task_name: Name of the task (e.g., 'generate_audio_task')
        duration_seconds: Time taken to complete task
        success: Whether task succeeded
        metadata: Additional metrics to log
    """
    try:
        metric_doc = {
            'task_name': task_name,
            'duration_seconds': duration_seconds,
            'success': success,
            'timestamp': firestore.SERVER_TIMESTAMP,
        }
        
        if metadata:
            metric_doc.update(metadata)
        
        db.collection('task_metrics').document().set(metric_doc)
        logger.debug(f"Task metric logged: {task_name} - {duration_seconds}s")
        
    except Exception as e:
        logger.error(f"Error logging task metric: {e}")


# Celery signal handlers
@task_prerun.connect
def task_prerun_handler(sender=None, task_id=None, task=None, args=None, kwargs=None, **extra):
    """
    Signal handler called before task execution.
    Logs task start time.
    """
    try:
        logger.info(f"[task_start] {task.name} (id={task_id})")
        
        # Store start time in task metadata
        if task_id and 'task_id' in kwargs:
            log_task_progress(
                kwargs['task_id'],
                'processing',
                progress=0,
            )
    except Exception as e:
        logger.error(f"Error in task_prerun_handler: {e}")


@task_postrun.connect
def task_postrun_handler(sender=None, task_id=None, task=None, result=None, state=None, **kwargs):
    """
    Signal handler called after task execution.
    Logs task completion time and result.
    """
    try:
        duration = kwargs.get('runtime', 0)
        logger.info(f"[task_complete] {task.name} (id={task_id}) - {duration:.2f}s")
        
        # Log metrics
        log_task_metric(
            task.name,
            duration,
            success=True,
            metadata={
                'celery_task_id': task_id,
                'result_summary': str(result)[:500] if result else None,
            }
        )
    except Exception as e:
        logger.error(f"Error in task_postrun_handler: {e}")


@task_failure.connect
def task_failure_handler(sender=None, task_id=None, exception=None, traceback=None, **kwargs):
    """
    Signal handler called when task fails.
    Logs task failure details.
    """
    try:
        logger.error(f"[task_failed] {sender.name} (id={task_id}) - {exception}")
        
        # Log metrics
        log_task_metric(
            sender.name,
            kwargs.get('einfo', {}).get('exc_duration', 0),
            success=False,
            metadata={
                'celery_task_id': task_id,
                'error': str(exception)[:500],
                'traceback': str(traceback)[:1000] if traceback else None,
            }
        )
    except Exception as e:
        logger.error(f"Error in task_failure_handler: {e}")


class TaskMonitor:
    """
    Utility class for monitoring task performance and health.
    """
    
    @staticmethod
    def get_task_stats(hours: int = 1) -> Dict[str, Any]:
        """
        Get task statistics for the last N hours.
        
        Args:
            hours: Number of hours to look back
            
        Returns:
            Dict with task statistics
        """
        try:
            from datetime import datetime, timedelta
            
            cutoff_time = datetime.utcnow() - timedelta(hours=hours)
            
            # Query metrics
            metrics = db.collection('task_metrics').where(
                'timestamp', '>=', cutoff_time
            ).stream()
            
            stats = {
                'total_tasks': 0,
                'successful_tasks': 0,
                'failed_tasks': 0,
                'avg_duration': 0,
                'by_task': {},
            }
            
            total_duration = 0
            
            for doc in metrics:
                data = doc.to_dict()
                stats['total_tasks'] += 1
                
                if data.get('success'):
                    stats['successful_tasks'] += 1
                else:
                    stats['failed_tasks'] += 1
                
                duration = data.get('duration_seconds', 0)
                total_duration += duration
                
                task_name = data.get('task_name', 'unknown')
                if task_name not in stats['by_task']:
                    stats['by_task'][task_name] = {
                        'count': 0,
                        'success': 0,
                        'total_duration': 0,
                    }
                
                stats['by_task'][task_name]['count'] += 1
                if data.get('success'):
                    stats['by_task'][task_name]['success'] += 1
                stats['by_task'][task_name]['total_duration'] += duration
            
            # Calculate averages
            if stats['total_tasks'] > 0:
                stats['avg_duration'] = total_duration / stats['total_tasks']
                stats['success_rate'] = stats['successful_tasks'] / stats['total_tasks']
            
            return stats
            
        except Exception as e:
            logger.error(f"Error getting task stats: {e}")
            return {}
    
    @staticmethod
    def get_queue_depth() -> Dict[str, int]:
        """
        Get current queue depths for all task queues.
        
        Returns:
            Dict mapping queue names to task counts
        """
        try:
            from app.celery_app import celery_app
            
            inspect = celery_app.control.inspect()
            active = inspect.active()
            reserved = inspect.reserved()
            
            queue_depths = {}
            
            if active:
                for worker, tasks in active.items():
                    queue_depths[f'{worker}_active'] = len(tasks)
            
            if reserved:
                for worker, tasks in reserved.items():
                    queue_depths[f'{worker}_reserved'] = len(tasks)
            
            return queue_depths
            
        except Exception as e:
            logger.error(f"Error getting queue depth: {e}")
            return {}
