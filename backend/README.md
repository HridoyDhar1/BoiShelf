# BoiShelf Backend - PDF Processing Service

## Overview

FastAPI-based backend service for PDF processing, including:
- **PDF Text Extraction**: Extract text from PDF files
- **Text-to-Speech (TTS)**: Convert PDF text to natural-sounding audio in English and Bangla
- **AI-Powered Notes Generation**: Generate structured study notes using Gemini AI

## Features

### 1. PDF Text Extraction
- Extract text from PDF files page by page
- Support for large PDFs with chunking
- PDF metadata extraction (title, author, etc.)

### 2. Audio Conversion (Audiobook)
- Convert any PDF into natural-sounding audio
- Supports English and Bangla languages
- Adjustable playback speed (0.5x - 2.0x)
- Uses Google Cloud Text-to-Speech API
- MP3 output format

### 3. AI-Powered Notes Generation
- Automatically generate structured study notes
- Multiple detail levels: short, medium, detailed
- Extracts key points and headings
- Generates comprehensive summary
- Uses Google Gemini AI
- Supports multiple languages

## Architecture

```
backend/
├── main.py                 # FastAPI application entry point
├── requirements.txt        # Python dependencies
├── .env.example            # Environment configuration template
└── app/
    ├── models/
    │   └── pdf_models.py   # Pydantic models for API requests/responses
    ├── services/
    │   ├── pdf_extraction_service.py    # PDF text extraction
    │   ├── tts_service.py               # Text-to-Speech conversion
    │   └── notes_generation_service.py  # AI notes generation
    ├── routes/
    │   └── pdf_routes.py    # API endpoint routes
    └── utils/
        ├── config.py        # Configuration management
        └── file_handler.py   # File operations and validation
```

## Setup Instructions

### 1. Prerequisites

- Python 3.9+
- Google Cloud Account (for TTS and Speech-to-Text)
- Google Gemini API Key

### 2. Installation

```bash
# Navigate to backend directory
cd backend

# Create virtual environment
python -m venv venv

# Activate virtual environment
source venv/bin/activate  # On Windows: venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt
```

### 3. Configuration

1. Create `.env` file from `.env.example`:
```bash
cp .env.example .env
```

2. Configure your credentials:
```
GOOGLE_CLOUD_KEY_PATH=path/to/your/google-service-account-key.json
GEMINI_API_KEY=your_gemini_api_key
```

### 4. Running the Service

```bash
# Development
python main.py

# Or using Uvicorn directly
uvicorn main:app --reload --host 0.0.0.0 --port 8000

# Production
uvicorn main:app --host 0.0.0.0 --port 8000 --workers 4
```

The API will be available at `http://localhost:8000`

## API Endpoints

### Upload PDF
```
POST /api/pdf/upload
- File: PDF file (multipart/form-data)
Response: File path and metadata
```

### Extract Text
```
GET /api/pdf/extract?pdf_path=/path/to/file.pdf
Response: Extracted text and page count
```

### Convert to Audio
```
POST /api/pdf/audio
Body:
{
  "pdf_path": "/path/to/file.pdf",
  "language": "en",
  "speed_rate": 1.0,
  "voice_code": "en-US-Neural2-A"
}
Response: Audio file and URL
```

### Generate Notes
```
POST /api/pdf/notes
Body:
{
  "pdf_path": "/path/to/file.pdf",
  "language": "en",
  "detail_level": "medium"
}
Response: Structured notes with summary
```

### Health Check
```
GET /api/pdf/health
Response: Service status
```

### Cleanup
```
DELETE /api/pdf/cleanup?max_age_hours=24
Response: Number of files cleaned
```

## API Documentation

Once the server is running, visit:
- **Swagger UI**: http://localhost:8000/docs
- **ReDoc**: http://localhost:8000/redoc

## Data Models

### AudioRequest
```python
{
  "pdf_path": "string",
  "language": "en|bn",
  "speed_rate": 0.5-2.0,
  "voice_code": "optional_string"
}
```

### AudioResponse
```python
{
  "status": "success|error",
  "audio_url": "string",
  "audio_file": "bytes",
  "duration": "float",
  "language": "string",
  "message": "string"
}
```

### NotesRequest
```python
{
  "pdf_path": "string",
  "language": "en|bn",
  "detail_level": "short|medium|detailed"
}
```

### NotesResponse
```python
{
  "status": "success|error",
  "notes": [
    {
      "heading": "string",
      "content": "string",
      "key_points": ["string"]
    }
  ],
  "summary": "string",
  "language": "string",
  "message": "string"
}
```

## Language Support

### Supported Languages
- **English** (en): en-US-Neural2-A, en-US-Neural2-C
- **Bangla** (bn): bn-IN-Neural2-A, bn-IN-Neural2-B

### Note Generation
- Both English and Bangla
- AI-powered content summarization in selected language

## Performance Considerations

- **Large PDFs**: Automatically chunked for processing
- **Audio Generation**: Processed chunk by chunk to handle large documents
- **Timeout**: 300 seconds (configurable)
- **File Cleanup**: Automatic cleanup of old files (default: 24 hours)

## Error Handling

All endpoints return structured error responses:
```python
{
  "status": "error",
  "message": "Error description",
  "error_code": "ERROR_CODE"
}
```

## Deployment

### Docker

```dockerfile
FROM python:3.11-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install -r requirements.txt
COPY . .
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
```

### Environment Variables (For Production)
- Ensure `.env` is set up with production credentials
- Use proper Google Cloud service account
- Configure CORS for Flutter app domain

## Troubleshooting

1. **Google Cloud Authentication Failed**
   - Verify `GOOGLE_CLOUD_KEY_PATH` points to valid service account JSON
   - Check service account has TTS API enabled

2. **Gemini API Errors**
   - Verify `GEMINI_API_KEY` is correct
   - Check API quota and rate limits

3. **PDF Extraction Issues**
   - Ensure PDF is valid and not corrupted
   - Check file size doesn't exceed `MAX_FILE_SIZE_MB`

4. **Audio Quality Issues**
   - Adjust `speed_rate` parameter
   - Try different voice codes
   - Verify internet connection (required for Google APIs)

## Integration with Flutter Frontend

The API is designed to be consumed by the Flutter frontend:

1. **Upload PDF**: Send PDF file to `/api/pdf/upload`
2. **Generate Audio**: Call `/api/pdf/audio` with extracted file path
3. **Generate Notes**: Call `/api/pdf/notes` with extracted file path
4. **Playback**: Use returned audio URL or file bytes with `just_audio`
5. **Display Notes**: Parse `NotesResponse` and render with `flutter_markdown`

## Future Enhancements

- [ ] Streaming audio response
- [ ] Real-time notes generation progress
- [ ] Custom voice synthesis
- [ ] Multi-language document support
- [ ] OCR for scanned PDFs
- [ ] Note export (PDF, Markdown)
- [ ] Caching layer for repeated conversions

## License

Part of BoiShelf application. All rights reserved.

## Support

For issues and questions, refer to the main BoiShelf documentation or contact the development team.
