"""Text-to-Speech service"""
import logging
from typing import Optional
from google.cloud import texttospeech
from app.utils.config import Config
from app.services.pdf_extraction_service import PDFExtractionService

logger = logging.getLogger(__name__)


class TTSService:
    """Service for converting text to speech"""
    
    def __init__(self):
        """Initialize TTS client"""
        try:
            if Config.GOOGLE_CLOUD_KEY_PATH:
                self.client = texttospeech.TextToSpeechClient()
            else:
                logger.warning("Google Cloud credentials not configured")
                self.client = None
        except Exception as e:
            logger.error(f"Error initializing TTS client: {str(e)}")
            self.client = None
    
    def convert_pdf_to_audio(
        self,
        pdf_path: str,
        language: str = "en",
        speed_rate: float = 1.0,
        gender: str = "male"
    ) -> Optional[bytes]:
        """
        Convert PDF text to audio
        
        Args:
            pdf_path: Path to PDF file
            language: Language code (en or bn)
            speed_rate: Playback speed (0.5-2.0)
            gender: Voice gender (male or female)
        
        Returns:
            Audio file in bytes
        """
        if not self.client:
            logger.error("TTS client not initialized")
            return None
        
        try:
            # Extract text from PDF
            text, num_pages = PDFExtractionService.extract_text_from_pdf(pdf_path)
            
            if not text:
                logger.error("Failed to extract text from PDF")
                return None
            
            logger.info(f"Extracted text from {num_pages} pages")
            
            # Clean text for better TTS
            text = self._clean_text_for_tts(text)
            
            # Split text into chunks (Google limit: 5000 characters)
            chunks = PDFExtractionService.chunk_text_for_processing(text, chunk_size=4000)
            logger.info(f"Split text into {len(chunks)} chunks")
            
            # Synthesize speech and combine audio
            audio_content = self._synthesize_text_chunks(
                chunks,
                language,
                speed_rate,
                gender
            )
            
            return audio_content
            
        except Exception as e:
            logger.error(f"Error converting PDF to audio: {str(e)}")
            return None
    
    def _clean_text_for_tts(self, text: str) -> str:
        """Clean text for better TTS output"""
        # Remove page markers and extra whitespace
        text = text.replace("--- Page", "\n--- Page")
        text = " ".join(text.split())  # Normalize whitespace
        return text
    
    def _synthesize_text_chunks(
        self,
        chunks: list,
        language: str,
        speed_rate: float,
        gender: str
    ) -> Optional[bytes]:
        """Synthesize text chunks and combine audio"""
        try:
            audio_content = b""
            language_code = Config.get_language_code(language)
            voice_name = Config.get_voice_name(language, gender)
            
            for i, chunk in enumerate(chunks):
                logger.info(f"Synthesizing chunk {i+1}/{len(chunks)}")
                
                synthesis_input = texttospeech.SynthesisInput(text=chunk)
                
                voice = texttospeech.VoiceSelectionParams(
                    language_code=language_code,
                    name=voice_name,
                )
                
                audio_config = texttospeech.AudioConfig(
                    audio_encoding=texttospeech.AudioEncoding.MP3,
                    speaking_rate=speed_rate,
                )
                
                response = self.client.synthesize_speech(
                    input=synthesis_input,
                    voice=voice,
                    audio_config=audio_config,
                )
                
                audio_content += response.audio_content
            
            return audio_content
            
        except Exception as e:
            logger.error(f"Error synthesizing text: {str(e)}")
            return None
    
    def convert_text_to_speech(
        self,
        text: str,
        language: str = "en",
        speed_rate: float = 1.0,
        gender: str = "male"
    ) -> Optional[bytes]:
        """
        Convert text directly to speech
        
        Args:
            text: Text to convert
            language: Language code
            speed_rate: Playback speed
            gender: Voice gender
        
        Returns:
            Audio content in bytes
        """
        if not self.client:
            logger.error("TTS client not initialized")
            return None
        
        try:
            text = self._clean_text_for_tts(text)
            chunks = PDFExtractionService.chunk_text_for_processing(text, chunk_size=4000)
            
            return self._synthesize_text_chunks(chunks, language, speed_rate, gender)
            
        except Exception as e:
            logger.error(f"Error converting text to speech: {str(e)}")
            return None
