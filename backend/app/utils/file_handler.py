"""File handling utilities"""
import os
import shutil
import logging
from pathlib import Path
from typing import Optional
from app.utils.config import Config

logger = logging.getLogger(__name__)


class FileHandler:
    """Handle file operations"""
    
    @staticmethod
    def save_upload_file(file_content: bytes, filename: str) -> Optional[str]:
        """Save uploaded file to disk"""
        try:
            # Validate filename
            filename = Path(filename).name
            file_path = os.path.join(Config.UPLOAD_DIRECTORY, filename)
            
            with open(file_path, "wb") as f:
                f.write(file_content)
            
            logger.info(f"File saved: {file_path}")
            return file_path
        except Exception as e:
            logger.error(f"Error saving file: {str(e)}")
            return None
    
    @staticmethod
    def save_audio_file(audio_content: bytes, filename: str) -> Optional[str]:
        """Save generated audio file to disk"""
        try:
            filename = Path(filename).name
            file_path = os.path.join(Config.AUDIO_DIRECTORY, filename)
            
            with open(file_path, "wb") as f:
                f.write(audio_content)
            
            logger.info(f"Audio file saved: {file_path}")
            return file_path
        except Exception as e:
            logger.error(f"Error saving audio file: {str(e)}")
            return None
    
    @staticmethod
    def delete_file(file_path: str) -> bool:
        """Delete a file"""
        try:
            if os.path.exists(file_path):
                os.remove(file_path)
                logger.info(f"File deleted: {file_path}")
                return True
            return False
        except Exception as e:
            logger.error(f"Error deleting file: {str(e)}")
            return False
    
    @staticmethod
    def file_exists(file_path: str) -> bool:
        """Check if file exists"""
        return os.path.exists(file_path)
    
    @staticmethod
    def get_file_size(file_path: str) -> Optional[int]:
        """Get file size in bytes"""
        try:
            if os.path.exists(file_path):
                return os.path.getsize(file_path)
            return None
        except Exception as e:
            logger.error(f"Error getting file size: {str(e)}")
            return None
    
    @staticmethod
    def validate_pdf_file(file_content: bytes, filename: str) -> bool:
        """Validate if file is a valid PDF"""
        try:
            # Check file extension
            if not filename.lower().endswith('.pdf'):
                logger.warning(f"Invalid file extension: {filename}")
                return False
            
            # Check PDF header
            if not file_content.startswith(b'%PDF'):
                logger.warning(f"Invalid PDF header: {filename}")
                return False
            
            # Check file size
            file_size_mb = len(file_content) / (1024 * 1024)
            if file_size_mb > Config.MAX_FILE_SIZE_MB:
                logger.warning(f"File too large: {file_size_mb}MB (max: {Config.MAX_FILE_SIZE_MB}MB)")
                return False
            
            return True
        except Exception as e:
            logger.error(f"Error validating PDF: {str(e)}")
            return False
    
    @staticmethod
    def cleanup_old_files(directory: str, max_age_hours: int = 24) -> int:
        """Clean up old files from directory"""
        import time
        cleaned = 0
        try:
            current_time = time.time()
            max_age_seconds = max_age_hours * 3600
            
            for filename in os.listdir(directory):
                file_path = os.path.join(directory, filename)
                if os.path.isfile(file_path):
                    file_age = current_time - os.path.getmtime(file_path)
                    if file_age > max_age_seconds:
                        os.remove(file_path)
                        cleaned += 1
            
            logger.info(f"Cleaned {cleaned} old files from {directory}")
            return cleaned
        except Exception as e:
            logger.error(f"Error cleaning up files: {str(e)}")
            return 0
