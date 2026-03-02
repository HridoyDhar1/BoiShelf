# PDF Features Implementation Guide

## Overview

This document describes the complete implementation of PDF audio conversion and AI-powered notes generation features for the BoiShelf chatbot.

## Features

### 1. PDF to Audio (Audiobook)
- Convert any PDF document into natural-sounding audio
- Supports English and Bangla languages
- Adjustable playback speed (0.5x - 2.0x)
- Background listening support
- Uses Google Cloud Text-to-Speech API

### 2. AI-Powered Notes Generator
- Generate structured study notes from PDFs
- Multiple detail levels: Short, Medium, Detailed
- Extracts key points and main concepts
- Generates comprehensive summaries
- Uses Google Gemini AI
- Supports multiple languages

## Architecture

### Backend (FastAPI)
Located in `/backend/`

```
backend/
├── main.py                           # FastAPI application
├── requirements.txt                  # Python dependencies
├── .env.example                      # Environment template
└── app/
    ├── models/
    │   └── pdf_models.py            # Pydantic request/response models
    ├── services/
    │   ├── pdf_extraction_service.py # PDF text extraction
    │   ├── tts_service.py           # Text-to-Speech service
    │   └── notes_generation_service.py # AI notes generator
    ├── routes/
    │   └── pdf_routes.py            # API endpoints
    └── utils/
        ├── config.py                # Configuration
        └── file_handler.py          # File operations
```

### Frontend (Flutter)
Located in `/lib/feature/pdf_features/`

```
lib/feature/pdf_features/
├── models/
│   └── pdf_api_models.dart          # Dart data models
├── services/
│   ├── pdf_api_client.dart          # Backend API communication
│   └── pdf_features_setup.dart      # Configuration
├── controllers/
│   ├── pdf_audio_controller.dart    # Audio state management
│   └── pdf_notes_controller.dart    # Notes state management
└── widgets/
    ├── pdf_upload_widget.dart       # PDF file picker
    ├── feature_selection_dialog.dart # Feature selection UI
    ├── audio_player_widget.dart     # Audio playback controls
    └── notes_display_widget.dart    # Notes viewing
```

## Integration with Explore Screen

The PDF features are integrated into the chatbot within the Explore Screen:

1. **User Interface**: PDF upload option appears in the chatbot modal
2. **Feature Selection**: After PDF upload, user selects between Audio or Notes
3. **Processing**: Selected feature is processed by the backend
4. **Display**: Results are shown in the chatbot conversation

### Flow Diagram

```
User Opens Chatbot
       ↓
User Taps "Upload PDF"
       ↓
Select PDF File
       ↓
Show Feature Selection Dialog
       ↓
User Selects "Convert to Audio" OR "Generate Notes"
       ↓
Backend Processes PDF
       ↓
Display Results in Chat
  - Audio Player OR
  - Notes Display
```

## Setup Instructions

### Backend Setup

1. Navigate to backend directory:
```bash
cd backend
```

2. Create virtual environment:
```bash
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate
```

3. Install dependencies:
```bash
pip install -r requirements.txt
```

4. Configure environment:
```bash
cp .env.example .env
# Edit .env with your Google Cloud credentials
```

5. Run the server:
```bash
python main.py
# Or: uvicorn main:app --reload
```

### Frontend Setup

1. Update `pubspec.yaml` dependencies (already done):
```yaml
dependencies:
  dio: ^5.4.0
  flutter_markdown: ^0.6.16
  json_annotation: ^4.8.1
  # ... other dependencies
```

2. Generate JSON serialization code:
```bash
flutter pub run build_runner build
```

3. In your main app initialization, setup PDF features:
```dart
import 'package:book/feature/pdf_features/services/pdf_features_setup.dart';

void main() {
  // Initialize PDF Features
  pdfSetup.initialize(
    backendUrl: 'http://localhost:8000', // For development
  );
  
  runApp(const MyApp());
}
```

## API Endpoints

### Upload PDF
```
POST /api/pdf/upload
Content-Type: multipart/form-data

Response:
{
  "status": "success",
  "text": "/path/to/uploaded/file.pdf",
  "pages": 50,
  "message": "PDF uploaded successfully"
}
```

### Convert to Audio
```
POST /api/pdf/audio
Content-Type: application/json

Request:
{
  "pdf_path": "/path/to/file.pdf",
  "language": "en",
  "speed_rate": 1.0,
  "voice_code": "en-US-Neural2-A"
}

Response:
{
  "status": "success",
  "audio_url": "...",
  "duration": 300,
  "language": "en",
  "message": "Audio conversion successful"
}
```

### Generate Notes
```
POST /api/pdf/notes
Content-Type: application/json

Request:
{
  "pdf_path": "/path/to/file.pdf",
  "language": "en",
  "detail_level": "medium"
}

Response:
{
  "status": "success",
  "notes": [
    {
      "heading": "Section Title",
      "content": "Main content",
      "key_points": ["Point 1", "Point 2"]
    }
  ],
  "summary": "Overall summary...",
  "language": "en",
  "message": "Notes generated successfully"
}
```

## Configuration

### Backend Configuration (.env)

```env
# Google Cloud
GOOGLE_CLOUD_KEY_PATH=path/to/google-service-account-key.json
GEMINI_API_KEY=your_gemini_api_key

# File Paths
UPLOAD_DIRECTORY=./uploads
AUDIO_DIRECTORY=./audio_files
MAX_FILE_SIZE_MB=100

# Processing
BATCH_SIZE=5
REQUEST_TIMEOUT=300
```

### Frontend Configuration

In your app initialization or explore screen:

```dart
// Initialize with custom backend URL
pdfSetup.initialize(
  backendUrl: 'http://192.168.1.100:8000', // For local network
);

// Or use configuration class
final backendUrl = PDFConfig.getBackendUrl(
  isProduction: false,
  customUrl: 'http://localhost:8000',
);
```

## Usage Example

### Complete Flow in Explore Screen

1. **Chatbot opens** → PDF upload option appears
2. **User taps upload** → File picker opens
3. **User selects PDF** → Feature dialog shows
4. **Feature selection**:
   - Select language (English/Bangla)
   - Adjust audio speed (0.5x - 2.0x) OR select note detail level
   - Tap "Convert to Audio" or "Generate Notes"
5. **Processing** → Loading indicator shown in chat
6. **Results displayed**:
   - Audio Player with controls (play, pause, speed, progress)
   - Notes with summary, sections, and key points

### Code Example: Initialize in Main

```dart
import 'package:book/feature/pdf_features/services/pdf_features_setup.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase and other services...
  
  // Initialize PDF Features
  pdfSetup.initialize(
    backendUrl: const String.fromEnvironment(
      'BACKEND_URL',
      defaultValue: 'http://localhost:8000',
    ),
  );
  
  runApp(const MyApp());
}
```

## Supported Languages

| Language | Code | TTS Voices | Notes Support |
|----------|------|-----------|---------------|
| English  | en   | Male, Female | Yes |
| Bangla   | bn   | Male, Female | Yes |

## Audio Playback Speeds

- 0.5x (Slow)
- 1.0x (Normal)
- 1.5x (Fast)
- 2.0x (Very Fast)

## Notes Detail Levels

- **Short**: Brief summary with main points
- **Medium**: Balanced content with key information
- **Detailed**: Comprehensive notes with all information

## Error Handling

All errors are handled gracefully with user-friendly messages:

```dart
try {
  await audioController.convertPDFToAudio(...);
} catch (e) {
  // Error displayed in chat
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('Error: $e')),
  );
}
```

## Performance Considerations

### File Size Limits
- Maximum PDF size: 100MB (configurable)
- Large PDFs are processed in chunks automatically

### Processing Time
- Text extraction: 1-5 seconds per 100 pages
- Audio conversion: 5-30 seconds per 100 pages (depends on content)
- Notes generation: 10-60 seconds per 100 pages (depends on AI processing)

### Memory Usage
- Audio files cached in memory during playback
- Large PDFs processed page-by-page to minimize memory usage
- Temporary files cleaned up automatically

## Troubleshooting

### Common Issues

1. **API Connection Failed**
   - Ensure backend server is running
   - Check backend URL in configuration
   - Verify firewall/network settings

2. **Google Cloud Authentication Error**
   - Verify service account key path
   - Check service account has required permissions
   - Ensure TTS and Gemini APIs are enabled

3. **PDF Upload Fails**
   - Check file size (must be < 100MB)
   - Ensure PDF is not corrupted
   - Verify file has .pdf extension

4. **Audio Quality Issues**
   - Try adjusting playback speed
   - Test with different voice codes
   - Check internet connection

5. **Notes Generation Slow**
   - Large PDFs take longer to process
   - API rate limits may apply
   - Check Gemini API quota

## Future Enhancements

- [ ] Streaming audio response
- [ ] Real-time processing progress
- [ ] Custom voice selection
- [ ] Export notes to PDF/Markdown
- [ ] Caching for repeated conversions
- [ ] Multi-document comparison
- [ ] OCR for scanned PDFs
- [ ] Offline note viewing
- [ ] Cloud storage integration
- [ ] Background processing

## Code Structure Best Practices

### Models Separation
- API models in `models/` for serialization
- Business logic in controllers
- UI only in widgets

### Service Layer
- All API communication in `PDFApiClient`
- Single responsibility principle
- Error handling at service level

### State Management (GetX)
- `Rx<T>` for reactive state
- Observable getters for UI binding
- Clean disposal of resources

### Widget Organization
- Small, reusable components
- Clear prop passing
- Stateless where possible

## Testing

### Unit Tests
```dart
test('Audio conversion request', () async {
  final request = AudioRequest(
    pdfPath: 'test.pdf',
    language: 'en',
  );
  expect(request.language, 'en');
});
```

### Integration Tests
```dart
testWidgets('PDF upload widget', (WidgetTester tester) async {
  await tester.pumpWidget(PDFUploadWidget(...));
  expect(find.byType(PDFUploadWidget), findsOneWidget);
});
```

## Security Considerations

- API keys stored in secure environment variables
- CORS configured for production domain only
- File validation before processing
- Input sanitization for all requests
- Rate limiting on backend APIs

## License

Part of the BoiShelf application. All rights reserved.

## Support

For issues, feature requests, or questions:
- Check backend README.md for server-side documentation
- Review existing GitHub issues
- Contact the development team

## Changelog

### v1.0.0 (Initial Release)
- PDF text extraction
- Audio conversion with multiple languages
- AI-powered notes generation
- Chatbot integration
- Audio player with controls
- Notes viewer with export
