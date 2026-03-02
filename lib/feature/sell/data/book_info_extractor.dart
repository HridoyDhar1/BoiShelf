import 'dart:io';
import 'dart:math' as math;
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class BookInfoExtractor {
  /// Extract book information from images using text recognition (with Bengali support)
  static Future<BookInfo> extractBookInfo(List<File> imageFiles) async {
    final BookInfo bookInfo = BookInfo();

    // Store all text for processing
    List<String> allTexts = [];

    try {
      // Process first image with text recognition
      if (imageFiles.isNotEmpty) {
        final inputImage = InputImage.fromFile(imageFiles[0]);

        // Use Latin script for primary recognition (supports multiple languages including Bengali digits and mixed text)
        String recognizedText = '';
        try {
          final textRecognizer = TextRecognizer(
            script: TextRecognitionScript.latin,
          );
          final RecognizedText result = await textRecognizer.processImage(
            inputImage,
          );
          recognizedText = result.text;
          await textRecognizer.close();
          print(
            '🔤 OCR result: ${recognizedText.substring(0, math.min(100, recognizedText.length))}...',
          );
        } catch (e) {
          print('OCR processing error: $e');
        }

        final finalText = recognizedText;

        if (finalText.isNotEmpty) {
          allTexts.add(finalText);
          _extractFromText(finalText, bookInfo, isFirstImage: true);
        }
      }

      // Process additional images for better information extraction
      if (imageFiles.length > 1) {
        for (int i = 1; i < imageFiles.length && i < 3; i++) {
          try {
            final inputImage = InputImage.fromFile(imageFiles[i]);

            // Try Latin script for supplementary images
            try {
              final textRecognizer = TextRecognizer(
                script: TextRecognitionScript.latin,
              );
              final RecognizedText recognizedText = await textRecognizer
                  .processImage(inputImage);
              if (recognizedText.text.isNotEmpty) {
                allTexts.add(recognizedText.text);
                _extractFromText(
                  recognizedText.text,
                  bookInfo,
                  isFirstImage: false,
                );
              }
              await textRecognizer.close();
            } catch (e) {
              print('Error processing image $i with Latin: $e');
            }
          } catch (e) {
            print('Error processing image $i: $e');
          }
        }
      }

      // If author not found, try to infer from front cover text
      if (bookInfo.author.isEmpty && allTexts.isNotEmpty) {
        bookInfo.author = _inferAuthor(allTexts[0]);
      }

      // Try to detect category from text
      if (bookInfo.category.isEmpty) {
        bookInfo.category = _detectCategory(allTexts.join(' '));
      }

      // Set extraction confidence
      bookInfo.confidence = _calculateConfidence(bookInfo);

      print('📚 Extracted Book Info: $bookInfo');
    } catch (e) {
      print('Error extracting book info: $e');
    }

    return bookInfo;
  }

  /// Extract information from recognized text with improved logic
  static void _extractFromText(
    String text,
    BookInfo bookInfo, {
    bool isFirstImage = true,
  }) {
    if (text.isEmpty) return;

    final lines = text.split('\n').where((l) => l.trim().isNotEmpty).toList();

    if (lines.isEmpty) return;

    // Extract title - first substantial line that isn't metadata
    if (isFirstImage && bookInfo.title.isEmpty) {
      for (var line in lines) {
        final trimmed = line.trim();

        // Skip if it looks like metadata or URL
        if (trimmed.contains('www') ||
            trimmed.contains('email') ||
            trimmed.contains('@') ||
            trimmed.contains('ISBN') ||
            trimmed.contains('http')) {
          continue;
        }

        // Use lines with reasonable length as title
        if (trimmed.isNotEmpty &&
            trimmed.length > 3 &&
            trimmed.length < 200 &&
            !trimmed.contains(RegExp(r'\d{10,}'))) {
          bookInfo.title = trimmed;
          print('📖 Title detected: $trimmed');
          break;
        }
      }
    }

    // Extract author - look for patterns and heuristics
    if (bookInfo.author.isEmpty && lines.length > 1) {
      for (int i = 0; i < lines.length - 1; i++) {
        final currentLine = lines[i].trim();
        final nextLine = lines[i + 1].trim();

        if (currentLine.isEmpty || nextLine.isEmpty) continue;

        // Pattern 1: Line after title that's shorter and simpler
        final isAfterTitle = i == 0 || i == 1;
        final isShorterThanTitle = nextLine.length < currentLine.length;
        final notANumber = !nextLine.contains(RegExp(r'\d{3,}'));
        final reasonableLength = nextLine.length > 2 && nextLine.length < 100;

        if (isAfterTitle &&
            isShorterThanTitle &&
            notANumber &&
            reasonableLength) {
          String candidate = nextLine;

          // Clean up candidate
          candidate = candidate
              .replaceAll(RegExp(r'[^\p{L}\s\-]', unicode: true), '')
              .trim();

          if (candidate.isNotEmpty && candidate.length > 2) {
            bookInfo.author = candidate;
            print('✍️ Author detected: $candidate');
            break;
          }
        }

        // Pattern 2: "by Author Name" or "Author:" patterns
        if (currentLine.toLowerCase().contains('by ') ||
            currentLine.toLowerCase().contains('author')) {
          final match = RegExp(
            r'(?:by|author)\s+([A-Za-zঅ-ঞ\s\-]+)',
            caseSensitive: false,
          ).firstMatch(currentLine);
          if (match != null) {
            bookInfo.author = match.group(1)?.trim() ?? '';
            print('✍️ Author detected from pattern: ${bookInfo.author}');
            break;
          }
        }
      }
    }

    // Look for ISBNs and other metadata
    _extractMetadata(text, bookInfo);
  }

  /// Extract metadata like ISBN from text
  static void _extractMetadata(String text, BookInfo bookInfo) {
    // ISBN pattern
    final isbnPattern = RegExp(r'ISBN[:\s]*([0-9\-]{10,})');
    final isbnMatch = isbnPattern.firstMatch(text);
    if (isbnMatch != null && bookInfo.isbn.isEmpty) {
      bookInfo.isbn = isbnMatch.group(1) ?? '';
    }

    // Year pattern
    final yearPattern = RegExp(r'\b(19|20)\d{2}\b');
    final yearMatches = yearPattern.allMatches(text);
    if (yearMatches.isNotEmpty && bookInfo.publicationYear.isEmpty) {
      bookInfo.publicationYear = yearMatches.first.group(0) ?? '';
    }
  }

  /// Infer author from front cover text with improved logic
  static String _inferAuthor(String frontCoverText) {
    if (frontCoverText.isEmpty) return '';

    final lines = frontCoverText
        .split('\n')
        .where((l) => l.trim().isNotEmpty)
        .toList();
    String author = '';

    // Try multiple patterns to find author
    // Pattern 1: "By Author Name" - supports multiple scripts
    final byPattern = RegExp(
      r'(?:by|Author)\s+([\p{L}\s\-\.]+)',
      unicode: true,
      caseSensitive: false,
    );
    final byMatch = byPattern.firstMatch(frontCoverText);
    if (byMatch != null) {
      author = byMatch.group(1)?.trim() ?? '';
      print('✍️ Found author with "by" pattern: $author');
      return author;
    }

    // Pattern 2: Usually author is the second or third non-empty line
    if (lines.length >= 2) {
      for (int i = 1; i < math.min(4, lines.length); i++) {
        final candidate = lines[i].trim();

        // Validate candidate
        if (candidate.isEmpty) continue;
        if (candidate.contains(RegExp(r'\d{10,}'))) continue; // Probably ISBN
        if (candidate.length > 100) continue; // Too long for author
        if (candidate.length < 2) continue; // Too short

        // Clean special characters but keep unicode for all scripts (Bengali, English, etc.) and other scripts
        final cleaned = candidate
            .replaceAll(RegExp(r'[^\p{L}\p{M}\s\-]', unicode: true), '')
            .trim();

        if (cleaned.isNotEmpty && cleaned.length > 2 && cleaned.length < 80) {
          author = cleaned;
          print('✍️ Found author at line $i: $author');
          return author;
        }
      }
    }

    return author;
  }

  /// Detect book category from text (supports both English and Bengali)
  static String _detectCategory(String text) {
    final textLower = text.toLowerCase();

    // Category keywords mapping (including Bengali terms)
    final categories = {
      'Novel': ['novel', 'fiction', 'story', 'narrative', 'উপন্যাস', 'গল্প'],
      'Science Fiction & Fantasy': [
        'science fiction',
        'fantasy',
        'sci-fi',
        'scifi',
        'dystopian',
      ],
      'Poetry': ['poetry', 'poem', 'verse', 'কবিতা', 'কাব্য'],
      'History': ['history', 'historical', 'ancient', 'medieval', 'ইতিহাস'],
      'Philosophy': [
        'philosophy',
        'philosophical',
        'ethics',
        'metaphysics',
        'দর্শন',
      ],
      'Biography': [
        'biography',
        'memoir',
        'autobiography',
        'life story',
        'জীবনী',
        'আত্মজীবনী',
      ],
      'Academic': [
        'textbook',
        'academic',
        'exam',
        'guide',
        'tutorial',
        'পাঠ্যপুস্তক',
        'শিক্ষা',
      ],
      'Children\'s': ['children', 'kids', 'juvenile', 'baby', 'শিশু', 'বাচ্চা'],
      'Religious': [
        'religious',
        'holy',
        'sacred',
        'spiritual',
        'ধর্ম',
        'পবিত্র',
        'আধ্যাত্মিক',
      ],
      'Comics': ['comic', 'graphic', 'manga', 'cartoon', 'কমিক্স'],
      'Self-Help': [
        'self-help',
        'motivation',
        'personal development',
        'success',
        'উন্নয়ন',
        'সফলতা',
      ],
      'Dictionary/Reference': [
        'dictionary',
        'reference',
        'encyclopedia',
        'অভিধান',
        'রেফারেন্স',
      ],
    };

    for (final entry in categories.entries) {
      for (final keyword in entry.value) {
        if (textLower.contains(keyword)) {
          print('📂 Category detected: ${entry.key}');
          return entry.key;
        }
      }
    }

    return '';
  }

  /// Calculate extraction confidence based on extracted data
  static double _calculateConfidence(BookInfo info) {
    double score = 0.0;

    // Title is the most important
    if (info.title.isNotEmpty && info.title.length > 3) {
      score += 0.5;
      print('✅ Title confidence: +0.5 (title: "${info.title}")');
    }

    // Author is important
    if (info.author.isNotEmpty && info.author.length > 2) {
      score += 0.3;
      print('✅ Author confidence: +0.3 (author: "${info.author}")');
    }

    if (info.isbn.isNotEmpty) {
      score += 0.1;
      print('✅ ISBN confidence: +0.1');
    }

    if (info.category.isNotEmpty) {
      score += 0.1;
      print('✅ Category confidence: +0.1 (category: "${info.category}")');
    }

    // Cap at 1.0
    score = math.min(1.0, score);
    print('📊 Final confidence score: ${(score * 100).toStringAsFixed(1)}%');

    return score;
  }

  /// Validate if extracted information seems reasonable
  static bool isValidExtraction(BookInfo info) {
    return info.title.isNotEmpty &&
        info.title.length > 3 &&
        info.title.length < 200;
  }
}

/// Model class for extracted book information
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

  /// Check if all critical fields are filled
  bool isComplete() {
    return title.isNotEmpty && author.isNotEmpty;
  }

  /// Get a summary of the extracted information
  String getSummary() {
    return '''
Title: ${title.isEmpty ? 'Not detected' : title}
Author: ${author.isEmpty ? 'Not detected' : author}
Category: ${category.isEmpty ? 'Not detected' : category}
ISBN: ${isbn.isEmpty ? 'Not found' : isbn}
Year: ${publicationYear.isEmpty ? 'Not found' : publicationYear}
Confidence: ${(confidence * 100).toStringAsFixed(1)}%
''';
  }

  @override
  String toString() {
    return 'BookInfo(title: $title, author: $author, category: $category, confidence: ${(confidence * 100).toStringAsFixed(1)}%)';
  }

  /// Convert to JSON map
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'author': author,
      'isbn': isbn,
      'category': category,
      'publication_year': publicationYear,
      'extraction_confidence': confidence,
    };
  }

  /// Create from JSON map
  static BookInfo fromMap(Map<String, dynamic> map) {
    return BookInfo(
      title: map['title'] ?? '',
      author: map['author'] ?? '',
      isbn: map['isbn'] ?? '',
      category: map['category'] ?? '',
      publicationYear: map['publication_year'] ?? '',
      confidence: (map['extraction_confidence'] ?? 0.0).toDouble(),
    );
  }
}
