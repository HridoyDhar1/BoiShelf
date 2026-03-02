"""PDF extraction service"""
import fitz  # PyMuPDF
import logging
from typing import Optional, Tuple
from app.utils.file_handler import FileHandler

logger = logging.getLogger(__name__)


class PDFExtractionService:
    """Service for extracting text from PDF files"""
    
    @staticmethod
    def extract_text_from_pdf(pdf_path: str) -> Tuple[Optional[str], Optional[int]]:
        """
        Extract all text from PDF file
        
        Returns:
            Tuple of (extracted_text, num_pages)
        """
        try:
            if not FileHandler.file_exists(pdf_path):
                logger.error(f"PDF file not found: {pdf_path}")
                return None, None
            
            doc = fitz.open(pdf_path)
            text = ""
            num_pages = doc.page_count
            
            for page_num in range(num_pages):
                page = doc[page_num]
                text += page.get_text()
                text += f"\n--- Page {page_num + 1} ---\n"
            
            doc.close()
            return text, num_pages
            
        except Exception as e:
            logger.error(f"Error extracting text from PDF: {str(e)}")
            return None, None
    
    @staticmethod
    def extract_text_by_pages(pdf_path: str) -> Optional[dict]:
        """
        Extract text page by page from PDF
        
        Returns:
            Dictionary with page numbers as keys and text as values
        """
        try:
            if not FileHandler.file_exists(pdf_path):
                logger.error(f"PDF file not found: {pdf_path}")
                return None
            
            doc = fitz.open(pdf_path)
            pages_text = {}
            
            for page_num in range(doc.page_count):
                page = doc[page_num]
                pages_text[page_num] = page.get_text()
            
            doc.close()
            return pages_text
            
        except Exception as e:
            logger.error(f"Error extracting pages from PDF: {str(e)}")
            return None
    
    @staticmethod
    def extract_text_from_page_range(
        pdf_path: str,
        start_page: int = 0,
        end_page: Optional[int] = None
    ) -> Optional[str]:
        """
        Extract text from specific page range
        
        Args:
            pdf_path: Path to PDF file
            start_page: Starting page (0-indexed)
            end_page: Ending page (0-indexed, inclusive)
        
        Returns:
            Extracted text
        """
        try:
            if not FileHandler.file_exists(pdf_path):
                logger.error(f"PDF file not found: {pdf_path}")
                return None
            
            doc = fitz.open(pdf_path)
            
            if start_page < 0 or start_page >= doc.page_count:
                logger.error(f"Invalid start page: {start_page}")
                return None
            
            if end_page is None:
                end_page = doc.page_count - 1
            
            if end_page >= doc.page_count:
                end_page = doc.page_count - 1
            
            text = ""
            for page_num in range(start_page, end_page + 1):
                page = doc[page_num]
                text += page.get_text()
                text += f"\n--- Page {page_num + 1} ---\n"
            
            doc.close()
            return text
            
        except Exception as e:
            logger.error(f"Error extracting page range from PDF: {str(e)}")
            return None
    
    @staticmethod
    def get_pdf_metadata(pdf_path: str) -> Optional[dict]:
        """Get PDF metadata"""
        try:
            if not FileHandler.file_exists(pdf_path):
                logger.error(f"PDF file not found: {pdf_path}")
                return None
            
            doc = fitz.open(pdf_path)
            metadata = {
                "total_pages": doc.page_count,
                "title": doc.metadata.get("title") or "Unknown",
                "author": doc.metadata.get("author") or "Unknown",
                "subject": doc.metadata.get("subject") or "Unknown",
                "creator": doc.metadata.get("creator") or "Unknown",
            }
            doc.close()
            return metadata
            
        except Exception as e:
            logger.error(f"Error getting PDF metadata: {str(e)}")
            return None
    
    @staticmethod
    def chunk_text_for_processing(text: str, chunk_size: int = 5000) -> list:
        """
        Split text into chunks for processing
        
        Args:
            text: Text to split
            chunk_size: Characters per chunk
        
        Returns:
            List of text chunks
        """
        chunks = []
        words = text.split()
        current_chunk = ""
        
        for word in words:
            if len(current_chunk) + len(word) + 1 <= chunk_size:
                current_chunk += word + " "
            else:
                if current_chunk:
                    chunks.append(current_chunk.strip())
                current_chunk = word + " "
        
        if current_chunk:
            chunks.append(current_chunk.strip())
        
        return chunks
