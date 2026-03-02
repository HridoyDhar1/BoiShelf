import 'dart:io';
import 'dart:math' as math;
import 'package:flutter_tesseract_ocr/flutter_tesseract_ocr.dart';

/// Tesseract-based Book Info Extractor with Bengali/English support
class TesseractBookExtractor {
  /// Extract book information using Tesseract (supports Bengali + English)
  static Future<BookInfo> extractBookInfo(List<File> imageFiles) async {
    final BookInfo bookInfo = BookInfo();
    List<String> allTexts = [];

    try {
      // Process first image with Tesseract (best for Indian scripts including Bengali)
      if (imageFiles.isNotEmpty) {
        try {
          print('📸 Processing image 0 with Tesseract...');
          String recognizedText = await FlutterTesseractOcr.extractText(
            imageFiles[0].path,
            language: 'ben+eng', // Bengali + English
            args: {
              "psm": "6", // Assume a single uniform block of text
              "oem": "1", // LSTM OCR (better accuracy)
            },
          );

          recognizedText = recognizedText.trim();
          print(
            '✨ Tesseract extracted ${recognizedText.length} characters from image 0',
          );

          if (recognizedText.isNotEmpty) {
            allTexts.add(recognizedText);
            _extractFromText(recognizedText, bookInfo, isFirstImage: true);
          }
        } catch (e) {
          print('❌ Tesseract error on image 0: $e');
        }
      }

      // Process additional images
      if (imageFiles.length > 1) {
        for (int i = 1; i < imageFiles.length && i < 3; i++) {
          try {
            print('📸 Processing image $i with Tesseract...');
            String recognizedText = await FlutterTesseractOcr.extractText(
              imageFiles[i].path,
              language: 'ben+eng',
              args: {"psm": "6", "oem": "1"},
            );

            recognizedText = recognizedText.trim();
            if (recognizedText.isNotEmpty) {
              allTexts.add(recognizedText);
              print('✨ Image $i extracted ${recognizedText.length} characters');
              _extractFromText(recognizedText, bookInfo, isFirstImage: false);
            }
          } catch (e) {
            print('❌ Tesseract error on image $i: $e');
          }
        }
      }

      // Fill missing fields with fallback strategies
      if (bookInfo.title.isEmpty && allTexts.isNotEmpty) {
        final lines = allTexts[0]
            .split('\n')
            .where((l) => l.trim().length > 3)
            .toList();
        if (lines.isNotEmpty) {
          bookInfo.title = lines.first.trim();
          print('💡 Fallback title from first line: ${bookInfo.title}');
        }
      }

      if (bookInfo.author.isEmpty && allTexts.isNotEmpty) {
        final lines = allTexts[0]
            .split('\n')
            .where((l) => l.trim().length > 2)
            .toList();
        if (lines.length > 1) {
          bookInfo.author = lines[1].trim();
          print('💡 Fallback author from second line: ${bookInfo.author}');
        }
      }

      if (bookInfo.category.isEmpty) {
        bookInfo.category = _detectCategoryAdvanced(allTexts.join(' '));
      }

      bookInfo.confidence = _calculateConfidenceAdvanced(bookInfo);

      print(
        '📚 Final: Title="${bookInfo.title}", Author="${bookInfo.author}", Confidence=${(bookInfo.confidence * 100).toStringAsFixed(1)}%',
      );
    } catch (e) {
      print('Extraction error: $e');
    }

    return bookInfo;
  }

  /// Extract title and author from text lines
  static void _extractFromText(
    String text,
    BookInfo bookInfo, {
    bool isFirstImage = true,
  }) {
    if (text.isEmpty) return;

    final lines = text.split('\n').where((l) => l.trim().isNotEmpty).toList();
    if (lines.isEmpty) return;

    // TITLE: Group consecutive lines together
    if (isFirstImage && bookInfo.title.isEmpty) {
      String? title = _extractTitleAdvanced(lines);
      if (title != null && title.isNotEmpty) {
        bookInfo.title = title;
        print('✅ Title: $title (grouped)');
      }
    }

    // AUTHOR: Search after title position
    if (bookInfo.author.isEmpty) {
      String? author = _findAuthorAfterTitle(lines, bookInfo.title);
      if (author != null && author.isNotEmpty) {
        bookInfo.author = author;
        print('✅ Author: $author');
      }
    }

    _extractMetadataAdvanced(text, bookInfo);
  }

  /// Extract title by grouping consecutive lines
  static String? _extractTitleAdvanced(List<String> lines) {
    if (lines.isEmpty) return null;
    List<String> titleCandidates = [];

    // Collect consecutive non-metadata lines (up to 3 lines or until metadata found)
    for (int i = 0; i < math.min(6, lines.length); i++) {
      final line = lines[i].trim();

      // Skip metadata and author-like lines at start
      if (_isMetadata(line) || line.length < 2) {
        if (titleCandidates.isNotEmpty) break;
        continue;
      }

      if (_looksLikeAuthorLine(line)) {
        if (titleCandidates.isNotEmpty) break;
        continue;
      }

      titleCandidates.add(line);

      // Stop after 3 consecutive lines or if we hit a long line (likely complete title)
      if (titleCandidates.length >= 3 || line.length > 60) break;
    }

    if (titleCandidates.isEmpty) return null;

    // Combine collected lines with spaces and clean up
    String combinedTitle = titleCandidates.join(' ').trim();
    combinedTitle = combinedTitle.replaceAll(RegExp(r'\s+'), ' ');

    // Validate final title
    if (combinedTitle.length >= 3 && combinedTitle.length <= 200) {
      return combinedTitle;
    }

    return null;
  }

  /// Check if line looks like an author/publisher line
  static bool _looksLikeAuthorLine(String line) {
    final lower = line.toLowerCase();

    // Author indicators (English and Bengali)
    if (lower.startsWith('by ') ||
        lower.startsWith('author') ||
        lower.startsWith('written by') ||
        lower.contains('লেখক') ||
        lower.contains('著者')) {
      return true;
    }

    // Publisher/metadata indicators
    if (lower.contains('publisher') ||
        lower.contains('publication') ||
        lower.contains('©') ||
        lower.contains('®')) {
      return true;
    }

    return false;
  }

  /// Find author by searching after title position
  static String? _findAuthorAfterTitle(List<String> lines, String title) {
    // Strategy 1: Explicit "by Author" pattern
    String? author = _findAuthorPattern(lines.join('\n'));
    if (author != null && author.isNotEmpty) return author;

    // Strategy 2: Find title position, then search next 3 lines for author
    int titleWordIndex = -1;
    for (int i = 0; i < lines.length; i++) {
      if (lines[i].contains(title)) {
        titleWordIndex = i;
        break;
      }
    }

    if (titleWordIndex >= 0) {
      for (
        int i = titleWordIndex + 1;
        i < math.min(titleWordIndex + 4, lines.length);
        i++
      ) {
        final line = lines[i].trim();
        if (line.isNotEmpty &&
            !_isMetadata(line) &&
            !_looksLikeAuthorLine(line) &&
            _isValidAuthorName(line)) {
          return line;
        }
      }
    }

    // Strategy 3: Find first capitalized proper noun after metadata
    bool foundTitle = false;
    for (final line in lines) {
      if (line.contains(title)) {
        foundTitle = true;
        continue;
      }

      if (foundTitle &&
          line.trim().isNotEmpty &&
          !_isMetadata(line) &&
          !_looksLikeAuthorLine(line) &&
          _looksLikeName(line) &&
          _isValidAuthorName(line)) {
        return line.trim();
      }
    }

    return null;
  }

  /// Find author using explicit patterns
  static String? _findAuthorPattern(String text) {
    final patterns = [
      RegExp(
        r'লেখক[\s\:=]*([^\n]*?)(?:\n|$)',
        caseSensitive: false,
        multiLine: true,
        unicode: true,
      ),
      RegExp(
        r'(?:^|\n)\s*(?:by|author|written by|著者)\s*[\:=]?\s*([a-zA-Z\u0980-\u09FF\u4E00-\u9FFF][^\n]*?)(?:\n|$)',
        caseSensitive: false,
        multiLine: true,
        unicode: true,
      ),
      RegExp(
        r'(?:by|Author)\s+([a-zA-Z\u0980-\u09FF\u4E00-\u9FFF]+(?:\s+[a-zA-Z\u0980-\u09FF\u4E00-\u9FFF]+)*)(?:\n|\s{2,}|$)',
        caseSensitive: false,
        unicode: true,
      ),
    ];

    for (final pattern in patterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        String candidate = match.group(1)?.trim() ?? '';
        if (_isValidAuthorName(candidate)) {
          return candidate;
        }
      }
    }
    return null;
  }

  /// Check if line looks like a proper name
  static bool _looksLikeName(String line) {
    if (_isMetadata(line) || line.length > 100 || line.length < 2) {
      return false;
    }

    final words = line.split(RegExp(r'\s+'));

    // Check for English names (capitalized words)
    int capitalizedWords = words
        .where((w) => w.isNotEmpty && w[0].toUpperCase() == w[0])
        .length;
    if (capitalizedWords >= 1 &&
        capitalizedWords <= 4 &&
        words.length >= 1 &&
        words.length <= 5) {
      return true;
    }

    // Check for Bengali names (contains Bengali script characters)
    if (line.contains(RegExp(r'[\u0980-\u09FF]', unicode: true))) {
      return words.length >= 1 && words.length <= 4;
    }

    // Check for mixed script names
    bool hasLetters = line.contains(RegExp(r'\p{L}', unicode: true));
    bool hasValidLength = words.length >= 1 && words.length <= 5;
    return hasLetters && hasValidLength;
  }

  /// Validate if string is reasonable author name
  static bool _isValidAuthorName(String candidate) {
    String clean = candidate
        .replaceAll(RegExp(r'[^\p{L}\s\-]', unicode: true), '')
        .trim();

    // Must have actual letters
    bool hasLetters = clean.contains(RegExp(r'\p{L}', unicode: true));

    return hasLetters &&
        clean.isNotEmpty &&
        clean.length >= 2 &&
        clean.length <= 80 &&
        !clean.contains(RegExp(r'^\d+$')) &&
        !clean.contains('www') &&
        !clean.contains('@');
  }

  /// Check if line is metadata
  static bool _isMetadata(String line) {
    return line.contains(RegExp(r'www|http|email|@|ISBN|price|\$|©|®')) ||
        line.contains(RegExp(r'^\d+$'));
  }

  /// Advanced metadata extraction
  static void _extractMetadataAdvanced(String text, BookInfo bookInfo) {
    // ISBN
    final isbnMatch = RegExp(r'ISBN[:\s]*([0-9\-]{10,})').firstMatch(text);
    if (isbnMatch != null && bookInfo.isbn.isEmpty) {
      bookInfo.isbn = isbnMatch.group(1) ?? '';
    }

    // Year
    final yearMatch = RegExp(r'\b(19|20)\d{2}\b').firstMatch(text);
    if (yearMatch != null && bookInfo.publicationYear.isEmpty) {
      bookInfo.publicationYear = yearMatch.group(0) ?? '';
    }
  }

  /// Advanced category detection
  static String _detectCategoryAdvanced(String text) {
    final textLower = text.toLowerCase();

    final categories = {
      'Novel': ['novel', 'fiction', 'story', 'উপন্যাস'],
      'Science Fiction': ['science fiction', 'sci-fi', 'fiction'],
      'Poetry': ['poetry', 'poem', 'কবিতা'],
      'History': ['history', 'historical', 'ইতিহাস'],
      'Academic': ['textbook', 'exam', 'guide', 'পাঠ্যপুস্তক'],
      'Biography': ['biography', 'memoir', 'জীবনী'],
      'Self-Help': ['self-help', 'motivation', 'development'],
    };

    for (final entry in categories.entries) {
      for (final keyword in entry.value) {
        if (textLower.contains(keyword)) {
          return entry.key;
        }
      }
    }
    return '';
  }

  /// Calculate confidence score
  static double _calculateConfidenceAdvanced(BookInfo info) {
    double score = 0.0;

    if (info.title.isNotEmpty && info.title.length > 3) score += 0.5;
    if (info.author.isNotEmpty && info.author.length > 2) score += 0.3;
    if (info.isbn.isNotEmpty) score += 0.1;
    if (info.category.isNotEmpty) score += 0.1;

    return math.min(1.0, score);
  }
}

// BookInfo model
class BookInfo {
  String title = '';
  String author = '';
  String isbn = '';
  String category = '';
  String publicationYear = '';
  double confidence = 0.0;

  BookInfo({
    this.title = '',
    this.author = '',
    this.isbn = '',
    this.category = '',
    this.publicationYear = '',
    this.confidence = 0.0,
  });

  bool isComplete() {
    return title.isNotEmpty && author.isNotEmpty;
  }

  @override
  String toString() {
    return 'BookInfo(title: $title, author: $author, category: $category, confidence: ${(confidence * 100).toStringAsFixed(1)}%)';
  }
}
