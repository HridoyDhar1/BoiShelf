from pydantic import BaseModel, Field
from typing import List, Optional
from enum import Enum


class LanguageEnum(str, Enum):
    ENGLISH = "en"
    BANGLA = "bn"


class AudioRequest(BaseModel):
    """Request model for PDF to audio conversion"""
    pdf_path: str = Field(..., description="Path or URL to the PDF file")
    language: LanguageEnum = Field(default=LanguageEnum.ENGLISH, description="Language for TTS")
    speed_rate: float = Field(default=1.0, ge=0.5, le=2.0, description="Playback speed (0.5-2.0)")
    voice_code: Optional[str] = Field(default=None, description="Google TTS voice code")


class NotesRequest(BaseModel):
    """Request model for PDF notes generation"""
    pdf_path: str = Field(..., description="Path or URL to the PDF file")
    language: LanguageEnum = Field(default=LanguageEnum.ENGLISH, description="Language for notes")
    detail_level: str = Field(default="medium", description="Detail level: short, medium, detailed")


class AudioResponse(BaseModel):
    """Response model for audio conversion"""
    status: str = Field(..., description="Status of conversion")
    audio_url: Optional[str] = Field(None, description="URL to download generated audio")
    audio_file: Optional[bytes] = Field(None, description="Audio file in bytes")
    duration: Optional[float] = Field(None, description="Duration in seconds")
    language: str = Field(..., description="Audio language")
    message: Optional[str] = Field(None, description="Status message")


class Note(BaseModel):
    """Individual note structure"""
    heading: str = Field(..., description="Section heading")
    content: str = Field(..., description="Note content")
    key_points: List[str] = Field(default=[], description="Key points")


class NotesResponse(BaseModel):
    """Response model for notes generation"""
    status: str = Field(..., description="Status of generation")
    notes: List[Note] = Field(default=[], description="Generated notes")
    summary: Optional[str] = Field(None, description="Overall summary")
    language: str = Field(..., description="Notes language")
    message: Optional[str] = Field(None, description="Status message")


class PDFExtractionResponse(BaseModel):
    """Response model for PDF text extraction"""
    status: str = Field(..., description="Status")
    text: Optional[str] = Field(None, description="Extracted text")
    pages: Optional[int] = Field(None, description="Number of pages")
    message: Optional[str] = Field(None, description="Status message")


class ErrorResponse(BaseModel):
    """Response model for errors"""
    status: str = Field(default="error", description="Error status")
    message: str = Field(..., description="Error message")
    error_code: Optional[str] = Field(None, description="Error code")
