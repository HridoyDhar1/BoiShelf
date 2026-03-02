"""Configuration utilities for PDF processing service"""
import os
from dotenv import load_dotenv
from typing import Optional

load_dotenv()


class Config:
    """Application configuration"""
    
    # API Keys
    GOOGLE_CLOUD_KEY_PATH: str = os.getenv("GOOGLE_CLOUD_KEY_PATH", "")
    GEMINI_API_KEY: str = os.getenv("GEMINI_API_KEY", "")
    
    # File paths
    UPLOAD_DIRECTORY: str = os.getenv("UPLOAD_DIRECTORY", "./uploads")
    AUDIO_DIRECTORY: str = os.getenv("AUDIO_DIRECTORY", "./audio_files")
    
    # Service settings
    MAX_FILE_SIZE_MB: int = int(os.getenv("MAX_FILE_SIZE_MB", "100"))
    ALLOWED_FILE_TYPES: list = ["pdf"]
    
    # TTS Settings
    TTS_LANGUAGE_CODE_EN: str = "en-US"
    TTS_LANGUAGE_CODE_BN: str = "bn-IN"
    TTS_VOICE_MALE_EN: str = "en-US-Neural2-A"
    TTS_VOICE_FEMALE_EN: str = "en-US-Neural2-C"
    TTS_VOICE_MALE_BN: str = "bn-IN-Neural2-A"
    TTS_VOICE_FEMALE_BN: str = "bn-IN-Neural2-B"
    
    # Batch settings (for processing large PDFs)
    BATCH_SIZE: int = int(os.getenv("BATCH_SIZE", "5"))
    
    # Timeout settings
    REQUEST_TIMEOUT: int = int(os.getenv("REQUEST_TIMEOUT", "300"))
    
    @staticmethod
    def get_language_code(language: str) -> str:
        """Get Google Cloud language code"""
        language_map = {
            "en": Config.TTS_LANGUAGE_CODE_EN,
            "bn": Config.TTS_LANGUAGE_CODE_BN,
        }
        return language_map.get(language, Config.TTS_LANGUAGE_CODE_EN)
    
    @staticmethod
    def get_voice_name(language: str, gender: str = "male") -> str:
        """Get Google Cloud voice name"""
        voice_map = {
            "en_male": Config.TTS_VOICE_MALE_EN,
            "en_female": Config.TTS_VOICE_FEMALE_EN,
            "bn_male": Config.TTS_VOICE_MALE_BN,
            "bn_female": Config.TTS_VOICE_FEMALE_BN,
        }
        key = f"{language}_{gender}"
        return voice_map.get(key, Config.TTS_VOICE_MALE_EN)


# Ensure directories exist
os.makedirs(Config.UPLOAD_DIRECTORY, exist_ok=True)
os.makedirs(Config.AUDIO_DIRECTORY, exist_ok=True)
