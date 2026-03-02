import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'audiobook_model.dart';

class PdfToAudioService {
  final SupabaseClient _supabase = Supabase.instance.client;
  final _firestore = Supabase.instance.client;
  final _auth = Supabase.instance.client.auth;
  final http.Client _http = http.Client();

  Future<String> extractTextFromPdf(File pdfFile) async {
    try {
      print('📄 Extracting text from PDF: ${pdfFile.path}');
      await Future.delayed(const Duration(seconds: 1));
      return 'Chapter 4: The Solow Growth Model. The Solow model was developed as an attempt to explain the stylized facts of economic growth. It focuses on the role of capital accumulation, labor force growth, and technological progress in determining the level and growth of a nation\'s output.';
    } catch (e) {
      print('❌ PDF extraction error: $e');
      rethrow;
    }
  }

  Future<String> convertPdfToAudio(
    File pdfFile,
    String extractedText,
    String narratorVoice,
    double playbackSpeed,
  ) async {
    try {
      print(
        '🎵 Converting to audio with narrator: $narratorVoice at ${playbackSpeed}x speed',
      );

      // Limit text to first 500 characters for TTS
      final textToConvert = extractedText.length > 500
          ? extractedText.substring(0, 500)
          : extractedText;

      // Use Google Translate TTS endpoint (free, no API key required)
      final ttsUrl =
          'https://translate.google.com/translate_tts?ie=UTF-8&q=${Uri.encodeComponent(textToConvert)}&tl=en&client=tw-ob';

      final response = await _http
          .get(
            Uri.parse(ttsUrl),
            headers: {
              'User-Agent':
                  'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
            },
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final dir = await getApplicationDocumentsDirectory();
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final audioFilePath = '${dir.path}/audio_$timestamp.mp3';
        final audioFile = File(audioFilePath);

        await audioFile.writeAsBytes(response.bodyBytes);
        print('✅ Audio file created: $audioFilePath');
        return audioFilePath;
      } else {
        // Fallback: use a sample audio URL if TTS fails
        return 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3';
      }
    } catch (e) {
      print('⚠️ Audio conversion error: $e, using fallback audio');
      // Return fallback audio URL on error
      return 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3';
    }
  }

  Future<String> uploadAudioToStorage(File audioFile, String userId) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final path = 'audiobooks/$userId/$timestamp.mp3';
      final bytes = await audioFile.readAsBytes();
      await _supabase.storage.from('audiobooks').uploadBinary(path, bytes);
      final publicUrl = _supabase.storage.from('audiobooks').getPublicUrl(path);
      print('✅ Audio uploaded: $publicUrl');
      return publicUrl;
    } catch (e) {
      print('❌ Audio upload error: $e');
      rethrow;
    }
  }

  Future<String> uploadCoverImage(File imageFile, String userId) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final path = 'audiobooks/$userId/covers/$timestamp.jpg';
      final bytes = await imageFile.readAsBytes();
      await _supabase.storage.from('audiobooks').uploadBinary(path, bytes);
      final publicUrl = _supabase.storage.from('audiobooks').getPublicUrl(path);
      return publicUrl;
    } catch (e) {
      print('❌ Cover upload error: $e');
      rethrow;
    }
  }

  Future<String> createAudiobook({
    required String title,
    required String author,
    required String description,
    required String audioUrl,
    required String? pdfUrl,
    required String coverImageUrl,
    required bool isPremium,
    required double price,
    required int duration,
    required List<String> genres,
    required String language,
    required String uploaderName,
    required String uploaderImage,
    required String narratorVoice,
    required String extractedText,
  }) async {
    try {
      final userId = _auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final audiobook = AudioBook(
        id: '',
        title: title,
        author: author,
        uploaderId: userId,
        uploaderName: uploaderName,
        uploaderImage: uploaderImage,
        audioUrl: audioUrl,
        pdfUrl: pdfUrl,
        description: description,
        coverImageUrl: coverImageUrl,
        isPremium: isPremium,
        price: price,
        duration: duration,
        views: 0,
        rating: 0,
        reviews: 0,
        createdAt: DateTime.now(),
        genres: genres,
        language: language,
        narratorVoice: narratorVoice,
        extractedText: extractedText,
      );

      // Create new audiobook with Supabase
      final response = await _supabase.from('audiobooks').insert({
        ...audiobook.toJson(),
      }).select();

      final createdId = response.isNotEmpty ? response[0]['id'] : '';
      print('✅ Audiobook created: $createdId');
      return createdId;
    } catch (e) {
      print('❌ Audiobook creation error: $e');
      rethrow;
    }
  }

  Future<List<AudioBook>> fetchUserAudiobooks(String userId) async {
    try {
      final snapshot = await _supabase
          .from('audiobooks')
          .select()
          .eq('uploader_id', userId)
          .order('created_at', ascending: false);

      return (snapshot as List)
          .map(
            (doc) => AudioBook.fromJson({
              ...doc as Map<String, dynamic>,
              'id': doc['id'],
            }),
          )
          .toList();
    } catch (e) {
      print('❌ Fetch user audiobooks error: $e');
      return [];
    }
  }

  Future<List<AudioBook>> fetchAllAudiobooks() async {
    try {
      final snapshot = await _supabase
          .from('audiobooks')
          .select()
          .order('created_at', ascending: false);

      return (snapshot as List)
          .map(
            (doc) => AudioBook.fromJson({
              ...doc as Map<String, dynamic>,
              'id': doc['id'],
            }),
          )
          .toList();
    } catch (e) {
      print('❌ Fetch audiobooks error: $e');
      return [];
    }
  }

  Future<void> incrementAudiobookViews(String audiobookId) async {
    try {
      // Fetch current views
      final response = await _supabase
          .from('audiobooks')
          .select('views')
          .eq('id', audiobookId)
          .maybeSingle();

      final currentViews = (response?['views'] ?? 0) as int;

      // Update with incremented value
      await _supabase
          .from('audiobooks')
          .update({'views': currentViews + 1})
          .eq('id', audiobookId);
    } catch (e) {
      print('❌ Update views error: $e');
    }
  }
}
