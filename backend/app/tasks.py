"""
Async task definitions for BoiShelf.
Handles PDF extraction, audio generation, notes generation with retry logic.
"""

from celery import shared_task
from app.services.pdf_extraction_service import PDFExtractionService
from app.services.tts_service import TTSService
from app.services.notes_generation_service import NotesGenerationService
from supabase import create_client, Client
import logging
from typing import Dict, Any
import traceback

logger = logging.getLogger(__name__)

# Initialize Supabase
SUPABASE_URL = "https://your-project.supabase.co"
SUPABASE_KEY = "your-anon-key"
supabase: Client = create_client(SUPABASE_URL, SUPABASE_KEY)


@shared_task(bind=True, max_retries=3, time_limit=30*60)
def generate_audio_task(
    self,
    pdf_path: str,
    user_id: str,
    task_id: str
) -> Dict[str, Any]:
    """
    Async task: Generate audio from PDF text extraction.
    
    Replaces synchronous 60s blocking operation with queued background task.
    Implements exponential backoff retry on failure.
    
    Args:
        pdf_path: Path to PDF file in Cloud Storage
        user_id: ID of user requesting audio generation
        task_id: Unique task identifier for status tracking
        
    Returns:
        Dict with status and result information
        
    Task Status Progression:
        queued → processing → completed/failed
    """
    try:
        logger.info(f"[generate_audio_task] Starting for task_id={task_id}, user={user_id}")
        
        # Update task status to processing
        db.collection('tasks').document(task_id).update({
            'status': 'processing',
            'started_at': firestore.SERVER_TIMESTAMP,
            'updated_at': firestore.SERVER_TIMESTAMP,
        })
        
        # Extract text from PDF (15-30s typically)
        logger.info(f"[generate_audio_task] Extracting text from {pdf_path}")
        text, page_count = PDFExtractionService.extract_text_from_pdf(pdf_path)
        
        if not text or len(text.strip()) == 0:
            raise ValueError("No text extracted from PDF")
        
        logger.info(f"[generate_audio_task] Extracted {page_count} pages from PDF")
        
        # Generate audio from text (30-60s typically)
        logger.info(f"[generate_audio_task] Generating audio (text length: {len(text)} chars)")
        audio_path = TTSService.generate_audio(text)
        
        logger.info(f"[generate_audio_task] Audio generated at {audio_path}")
        
        # Save result to Firestore
        db.collection('tasks').document(task_id).update({
            'status': 'completed',
            'progress': 100,
            'result': {
                'audio_path': audio_path,
                'text_length': len(text),
                'pages': page_count,
                'generated_at': firestore.SERVER_TIMESTAMP,
            },
            'completed_at': firestore.SERVER_TIMESTAMP,
            'updated_at': firestore.SERVER_TIMESTAMP,
        })
        
        logger.info(f"[generate_audio_task] Task completed successfully: {task_id}")
        return {
            'status': 'completed',
            'task_id': task_id,
            'audio_path': audio_path,
            'pages': page_count,
        }
        
    except Exception as exc:
        logger.error(f"[generate_audio_task] Error processing task {task_id}: {exc}")
        logger.error(traceback.format_exc())
        
        # Update task status to failed
        db.collection('tasks').document(task_id).update({
            'status': 'failed',
            'error': str(exc),
            'retry_count': self.request.retries,
            'updated_at': firestore.SERVER_TIMESTAMP,
        })
        
        # Retry with exponential backoff: 2^retries seconds
        retry_in = 2 ** self.request.retries
        logger.info(f"[generate_audio_task] Retrying in {retry_in}s (attempt {self.request.retries + 1}/3)")
        
        raise self.retry(exc=exc, countdown=retry_in)


@shared_task(bind=True, max_retries=3, time_limit=30*60)
def generate_notes_task(
    self,
    pdf_path: str,
    user_id: str,
    task_id: str
) -> Dict[str, Any]:
    """
    Async task: Generate notes/summary from PDF text extraction.
    
    Replaces synchronous 20s blocking operation with queued background task.
    Uses AI service to generate concise study notes.
    
    Args:
        pdf_path: Path to PDF file in Cloud Storage
        user_id: ID of user requesting notes generation
        task_id: Unique task identifier for status tracking
        
    Returns:
        Dict with status and notes content
    """
    try:
        logger.info(f"[generate_notes_task] Starting for task_id={task_id}, user={user_id}")
        
        # Update task status to processing
        db.collection('tasks').document(task_id).update({
            'status': 'processing',
            'started_at': firestore.SERVER_TIMESTAMP,
            'updated_at': firestore.SERVER_TIMESTAMP,
        })
        
        # Extract text from PDF
        logger.info(f"[generate_notes_task] Extracting text from {pdf_path}")
        text, page_count = PDFExtractionService.extract_text_from_pdf(pdf_path)
        
        if not text or len(text.strip()) == 0:
            raise ValueError("No text extracted from PDF")
        
        # Generate notes (10-20s typically)
        logger.info(f"[generate_notes_task] Generating notes (text length: {len(text)} chars)")
        notes = NotesGenerationService.generate_notes(text)
        
        logger.info(f"[generate_notes_task] Notes generated ({len(notes)} chars)")
        
        # Save result to Firestore
        db.collection('tasks').document(task_id).update({
            'status': 'completed',
            'progress': 100,
            'result': {
                'notes': notes,
                'text_length': len(text),
                'pages': page_count,
                'generated_at': firestore.SERVER_TIMESTAMP,
            },
            'completed_at': firestore.SERVER_TIMESTAMP,
            'updated_at': firestore.SERVER_TIMESTAMP,
        })
        
        logger.info(f"[generate_notes_task] Task completed successfully: {task_id}")
        return {
            'status': 'completed',
            'task_id': task_id,
            'notes_length': len(notes),
            'pages': page_count,
        }
        
    except Exception as exc:
        logger.error(f"[generate_notes_task] Error processing task {task_id}: {exc}")
        logger.error(traceback.format_exc())
        
        db.collection('tasks').document(task_id).update({
            'status': 'failed',
            'error': str(exc),
            'retry_count': self.request.retries,
            'updated_at': firestore.SERVER_TIMESTAMP,
        })
        
        retry_in = 2 ** self.request.retries
        logger.info(f"[generate_notes_task] Retrying in {retry_in}s (attempt {self.request.retries + 1}/3)")
        
        raise self.retry(exc=exc, countdown=retry_in)


@shared_task(bind=True, max_retries=2, time_limit=30*60)
def extract_and_process_task(
    self,
    pdf_path: str,
    user_id: str,
    task_id: str
) -> Dict[str, Any]:
    """
    Async task: Extract text + generate audio + generate notes.
    
    Replaces synchronous 80-100s blocking operation with queued background task.
    Executes all processing asynchronously with detailed progress tracking.
    
    Args:
        pdf_path: Path to PDF file in Cloud Storage
        user_id: ID of user requesting full processing
        task_id: Unique task identifier for status tracking
        
    Returns:
        Dict with completion status and result summary
    """
    try:
        logger.info(f"[extract_and_process_task] Starting full PDF processing: task_id={task_id}")
        
        # Phase 1: Extraction
        db.collection('tasks').document(task_id).update({
            'status': 'processing_extraction',
            'progress': 10,
            'started_at': firestore.SERVER_TIMESTAMP,
            'updated_at': firestore.SERVER_TIMESTAMP,
        })
        
        logger.info(f"[extract_and_process_task] Phase 1: Extracting text from {pdf_path}")
        text, page_count = PDFExtractionService.extract_text_from_pdf(pdf_path)
        
        if not text or len(text.strip()) == 0:
            raise ValueError("No text extracted from PDF")
        
        logger.info(f"[extract_and_process_task] Extracted {page_count} pages ({len(text)} chars)")
        
        # Phase 2: Audio + Notes Generation (can parallelize in future with task groups)
        db.collection('tasks').document(task_id).update({
            'status': 'processing_audio_notes',
            'progress': 40,
            'pages_extracted': page_count,
            'updated_at': firestore.SERVER_TIMESTAMP,
        })
        
        # Generate audio
        logger.info(f"[extract_and_process_task] Phase 2a: Generating audio")
        audio_path = TTSService.generate_audio(text)
        logger.info(f"[extract_and_process_task] Audio generated: {audio_path}")
        
        # Update mid-progress
        db.collection('tasks').document(task_id).update({
            'progress': 70,
        })
        
        # Generate notes
        logger.info(f"[extract_and_process_task] Phase 2b: Generating notes")
        notes = NotesGenerationService.generate_notes(text)
        logger.info(f"[extract_and_process_task] Notes generated ({len(notes)} chars)")
        
        # Phase 3: Save Results
        logger.info(f"[extract_and_process_task] Phase 3: Saving results")
        db.collection('tasks').document(task_id).update({
            'status': 'completed',
            'progress': 100,
            'result': {
                'text_extracted': bool(text),
                'pages': page_count,
                'text_length': len(text),
                'audio_path': audio_path,
                'notes': notes,
                'notes_length': len(notes),
                'completed_at': firestore.SERVER_TIMESTAMP,
            },
            'completed_at': firestore.SERVER_TIMESTAMP,
            'updated_at': firestore.SERVER_TIMESTAMP,
        })
        
        logger.info(f"[extract_and_process_task] Full processing completed successfully: {task_id}")
        return {
            'status': 'completed',
            'task_id': task_id,
            'pages': page_count,
            'audio_path': audio_path,
        }
        
    except Exception as exc:
        logger.error(f"[extract_and_process_task] Error in full processing: {exc}")
        logger.error(traceback.format_exc())
        
        db.collection('tasks').document(task_id).update({
            'status': 'failed',
            'error': str(exc),
            'retry_count': self.request.retries,
            'updated_at': firestore.SERVER_TIMESTAMP,
        })
        
        retry_in = 2 ** self.request.retries
        logger.info(f"[extract_and_process_task] Retrying in {retry_in}s (attempt {self.request.retries + 1}/2)")
        
        raise self.retry(exc=exc, countdown=retry_in)


@shared_task(bind=True, max_retries=1)
def cleanup_old_tasks(self) -> Dict[str, Any]:
    """
    Periodic task: Clean up old completed tasks from Firestore.
    
    Removes tasks older than 7 days to manage database size.
    Runs once daily via Celery Beat.
    
    Returns:
        Dict with number of tasks deleted
    """
    try:
        from datetime import datetime, timedelta
        
        logger.info("[cleanup_old_tasks] Starting cleanup of old tasks")
        
        # Calculate cutoff date (7 days ago)
        cutoff_date = datetime.utcnow() - timedelta(days=7)
        
        # Query old completed tasks
        query = db.collection('tasks').where(
            'completed_at', '<', cutoff_date
        ).where(
            'status', '==', 'completed'
        ).limit(100)  # Batch delete
        
        docs = query.stream()
        deleted_count = 0
        
        for doc in docs:
            doc.reference.delete()
            deleted_count += 1
        
        logger.info(f"[cleanup_old_tasks] Deleted {deleted_count} old tasks")
        
        return {
            'status': 'completed',
            'tasks_deleted': deleted_count,
        }
        
    except Exception as exc:
        logger.error(f"[cleanup_old_tasks] Error during cleanup: {exc}")
        raise self.retry(exc=exc, countdown=300)  # Retry in 5 minutes
