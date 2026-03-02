"""PDF Processing API Routes"""
import logging
from fastapi import APIRouter, UploadFile, File, HTTPException, Query
from app.models.pdf_models import (
    AudioRequest, NotesRequest, AudioResponse, NotesResponse, 
    PDFExtractionResponse, ErrorResponse, LanguageEnum
)
from app.services.pdf_extraction_service import PDFExtractionService
from app.services.tts_service import TTSService
from app.services.notes_generation_service import NotesGenerationService
from app.utils.file_handler import FileHandler
import os

logger = logging.getLogger(__name__)

router = APIRouter(prefix="/api/pdf", tags=["PDF Processing"])

# Initialize services
pdf_extraction_service = PDFExtractionService()
tts_service = TTSService()
notes_service = NotesGenerationService()


@router.post("/upload", response_model=PDFExtractionResponse)
async def upload_pdf(file: UploadFile = File(...)):
    """
    Upload a PDF file
    
    Returns:
        File path and metadata
    """
    try:
        # Read file content
        content = await file.read()
        
        # Validate PDF
        if not FileHandler.validate_pdf_file(content, file.filename):
            logger.warning(f"Invalid PDF file: {file.filename}")
            raise HTTPException(
                status_code=400,
                detail="Invalid PDF file"
            )
        
        # Save file
        file_path = FileHandler.save_upload_file(content, file.filename)
        
        if not file_path:
            raise HTTPException(
                status_code=500,
                detail="Failed to save file"
            )
        
        # Get metadata
        metadata = PDFExtractionService.get_pdf_metadata(file_path)
        
        return PDFExtractionResponse(
            status="success",
            text=file_path,  # Return file path
            pages=metadata.get("total_pages") if metadata else None,
            message=f"PDF uploaded successfully"
        )
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error uploading PDF: {str(e)}")
        raise HTTPException(
            status_code=500,
            detail=str(e)
        )


@router.post("/extract", response_model=PDFExtractionResponse)
async def extract_text(pdf_path: str = Query(...)):
    """
    Extract text from PDF
    
    Args:
        pdf_path: Path to PDF file
    
    Returns:
        Extracted text and metadata
    """
    try:
        text, num_pages = PDFExtractionService.extract_text_from_pdf(pdf_path)
        
        if not text:
            raise HTTPException(
                status_code=400,
                detail="Failed to extract text from PDF"
            )
        
        return PDFExtractionResponse(
            status="success",
            text=text,
            pages=num_pages,
            message=f"Text extracted from {num_pages} pages"
        )
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error extracting text: {str(e)}")
        raise HTTPException(
            status_code=500,
            detail=str(e)
        )


@router.post("/audio", response_model=AudioResponse)
async def convert_to_audio(request: AudioRequest):
    """
    Convert PDF to audio
    
    Args:
        request: Audio conversion request
    
    Returns:
        Audio URL or file
    """
    try:
        # Validate file exists
        if not FileHandler.file_exists(request.pdf_path):
            raise HTTPException(
                status_code=404,
                detail="PDF file not found"
            )
        
        # Convert to audio
        audio_content = tts_service.convert_pdf_to_audio(
            request.pdf_path,
            language=request.language,
            speed_rate=request.speed_rate
        )
        
        if not audio_content:
            raise HTTPException(
                status_code=500,
                detail="Failed to convert PDF to audio"
            )
        
        # Save audio file
        filename = f"audio_{os.path.basename(request.pdf_path)}.mp3"
        audio_path = FileHandler.save_audio_file(audio_content, filename)
        
        return AudioResponse(
            status="success",
            audio_file=audio_content,
            audio_url=f"/api/pdf/audio/{os.path.basename(audio_path)}" if audio_path else None,
            duration=len(audio_content) / (32000),  # Approximate duration
            language=request.language,
            message="Audio conversion successful"
        )
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error converting to audio: {str(e)}")
        raise HTTPException(
            status_code=500,
            detail=str(e)
        )


@router.post("/notes", response_model=NotesResponse)
async def generate_notes(request: NotesRequest):
    """
    Generate study notes from PDF
    
    Args:
        request: Notes generation request
    
    Returns:
        Generated notes
    """
    try:
        # Validate file exists
        if not FileHandler.file_exists(request.pdf_path):
            raise HTTPException(
                status_code=404,
                detail="PDF file not found"
            )
        
        # Generate notes
        result = notes_service.generate_notes_from_pdf(
            request.pdf_path,
            detail_level=request.detail_level,
            language=request.language
        )
        
        if not result:
            raise HTTPException(
                status_code=500,
                detail="Failed to generate notes"
            )
        
        return NotesResponse(
            status=result.get("status", "error"),
            notes=result.get("notes", []),
            summary=result.get("summary"),
            language=request.language,
            message=result.get("message", "Notes generated successfully")
        )
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error generating notes: {str(e)}")
        raise HTTPException(
            status_code=500,
            detail=str(e)
        )


@router.get("/health")
async def health_check():
    """Health check endpoint"""
    return {
        "status": "healthy",
        "services": {
            "pdf_extraction": "available",
            "tts": "available" if tts_service.client else "unavailable",
            "notes_generation": "available" if notes_service.model else "unavailable",
        }
    }


@router.delete("/cleanup")
async def cleanup_old_files(max_age_hours: int = 24):
    """
    Clean up old files
    
    Args:
        max_age_hours: Maximum age of files to keep
    
    Returns:
        Number of files cleaned
    """
    try:
        from app.utils.config import Config
        
        upload_cleaned = FileHandler.cleanup_old_files(
            Config.UPLOAD_DIRECTORY,
            max_age_hours
        )
        audio_cleaned = FileHandler.cleanup_old_files(
            Config.AUDIO_DIRECTORY,
            max_age_hours
        )
        
        return {
            "status": "success",
            "upload_files_cleaned": upload_cleaned,
            "audio_files_cleaned": audio_cleaned,
            "total_cleaned": upload_cleaned + audio_cleaned
        }
        
    except Exception as e:
        logger.error(f"Error cleaning up: {str(e)}")
        raise HTTPException(
            status_code=500,
            detail=str(e)
        )
