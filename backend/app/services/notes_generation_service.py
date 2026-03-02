"""AI-Powered Notes Generation Service"""
import logging
from typing import Optional, List
import google.generativeai as genai
from app.utils.config import Config
from app.services.pdf_extraction_service import PDFExtractionService
from app.models.pdf_models import Note

logger = logging.getLogger(__name__)


class NotesGenerationService:
    """Service for generating study notes from PDFs using Gemini AI"""
    
    def __init__(self):
        """Initialize Gemini AI"""
        try:
            if Config.GEMINI_API_KEY:
                genai.configure(api_key=Config.GEMINI_API_KEY)
                self.model = genai.GenerativeModel('gemini-pro')
            else:
                logger.warning("Gemini API key not configured")
                self.model = None
        except Exception as e:
            logger.error(f"Error initializing Gemini: {str(e)}")
            self.model = None
    
    def generate_notes_from_pdf(
        self,
        pdf_path: str,
        detail_level: str = "medium",
        language: str = "en"
    ) -> Optional[dict]:
        """
        Generate structured study notes from PDF
        
        Args:
            pdf_path: Path to PDF file
            detail_level: Level of detail (short, medium, detailed)
            language: Language for notes (en or bn)
        
        Returns:
            Dictionary with notes structure
        """
        if not self.model:
            logger.error("Gemini model not initialized")
            return None
        
        try:
            # Extract text from PDF
            text, num_pages = PDFExtractionService.extract_text_from_pdf(pdf_path)
            
            if not text:
                logger.error("Failed to extract text from PDF")
                return None
            
            logger.info(f"Generating notes from {num_pages} pages")
            
            # Split into chunks for processing
            chunks = PDFExtractionService.chunk_text_for_processing(text, chunk_size=5000)
            
            # Generate notes for each chunk
            all_notes = []
            for i, chunk in enumerate(chunks):
                logger.info(f"Processing chunk {i+1}/{len(chunks)}")
                
                chunk_notes = self._generate_notes_for_chunk(
                    chunk,
                    detail_level,
                    language
                )
                
                if chunk_notes:
                    all_notes.extend(chunk_notes)
            
            # Generate overall summary
            summary = self._generate_summary(text, language)
            
            return {
                "status": "success",
                "notes": all_notes,
                "summary": summary,
                "total_chunks": len(chunks),
                "language": language,
            }
            
        except Exception as e:
            logger.error(f"Error generating notes: {str(e)}")
            return {
                "status": "error",
                "message": str(e),
                "notes": [],
            }
    
    def _generate_notes_for_chunk(
        self,
        text: str,
        detail_level: str,
        language: str
    ) -> Optional[List[dict]]:
        """Generate notes for a text chunk"""
        try:
            detail_map = {
                "short": "concise",
                "medium": "detailed but organized",
                "detailed": "very detailed and comprehensive",
            }
            
            detail_desc = detail_map.get(detail_level, "detailed but organized")
            
            prompt = f"""
            Please analyze the following text and generate structured study notes.
            
            Requirements:
            - Generate notes that are {detail_desc}
            - Organize into clear sections with headings
            - Include key points for each section
            - Use simple language
            - Language: {"English" if language == "en" else "Bangla"}
            
            Text:
            {text}
            
            Format your response as JSON with this structure:
            {{
                "notes": [
                    {{
                        "heading": "Section Title",
                        "content": "Main content description",
                        "key_points": ["Point 1", "Point 2", "Point 3"]
                    }}
                ]
            }}
            """
            
            response = self.model.generate_content(prompt)
            
            # Parse response (it should be JSON-like)
            response_text = response.text
            
            # Extract JSON-like structure
            import re
            import json
            
            json_match = re.search(r'\{.*\}', response_text, re.DOTALL)
            if json_match:
                try:
                    json_str = json_match.group(0)
                    parsed = json.loads(json_str)
                    return parsed.get("notes", [])
                except:
                    # Fallback to simple parsing
                    return self._parse_notes_manually(response_text)
            
            return self._parse_notes_manually(response_text)
            
        except Exception as e:
            logger.error(f"Error generating notes for chunk: {str(e)}")
            return None
    
    def _parse_notes_manually(self, text: str) -> List[dict]:
        """Fallback manual parsing of notes"""
        notes = []
        
        # Try to extract sections
        sections = text.split("\n\n")
        
        for section in sections:
            if section.strip():
                lines = section.strip().split("\n")
                if len(lines) > 0:
                    heading = lines[0].strip("# ").strip("**").strip("*")
                    content = "\n".join(lines[1:]).strip() if len(lines) > 1 else ""
                    
                    if heading:
                        notes.append({
                            "heading": heading,
                            "content": content,
                            "key_points": []
                        })
        
        return notes
    
    def _generate_summary(self, text: str, language: str) -> Optional[str]:
        """Generate overall summary of the document"""
        try:
            prompt = f"""
            Please provide a comprehensive summary of the following text in 2-3 paragraphs.
            Language: {"English" if language == "en" else "Bangla"}
            
            Text:
            {text[:2000]}...
            
            Summary:
            """
            
            response = self.model.generate_content(prompt)
            return response.text
            
        except Exception as e:
            logger.error(f"Error generating summary: {str(e)}")
            return None
    
    def generate_notes_from_text(
        self,
        text: str,
        detail_level: str = "medium",
        language: str = "en"
    ) -> Optional[dict]:
        """
        Generate notes directly from text
        
        Args:
            text: Text content
            detail_level: Level of detail
            language: Language for notes
        
        Returns:
            Dictionary with notes
        """
        if not self.model:
            logger.error("Gemini model not initialized")
            return None
        
        try:
            chunks = PDFExtractionService.chunk_text_for_processing(text, chunk_size=5000)
            all_notes = []
            
            for chunk in chunks:
                chunk_notes = self._generate_notes_for_chunk(
                    chunk,
                    detail_level,
                    language
                )
                
                if chunk_notes:
                    all_notes.extend(chunk_notes)
            
            summary = self._generate_summary(text, language)
            
            return {
                "status": "success",
                "notes": all_notes,
                "summary": summary,
                "language": language,
            }
            
        except Exception as e:
            logger.error(f"Error generating notes from text: {str(e)}")
            return None
