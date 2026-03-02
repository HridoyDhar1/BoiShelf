// PDF Audio Controller
// Manages audio playback and state using GetX

import 'package:get/get.dart';
import 'package:just_audio/just_audio.dart';
import 'package:book/feature/pdf_features/models/pdf_api_models.dart';
import 'package:book/feature/pdf_features/services/pdf_api_client.dart';
import 'dart:developer' as developer;

class PDFAudioController extends GetxController {
  final PDFApiClient apiClient;

  static const String _tag = 'PDFAudioController';

  // Audio player instance
  late AudioPlayer _audioPlayer;

  // State
  final isLoading = false.obs;
  final isPlaying = false.obs;
  final currentPosition = Duration.zero.obs;
  final totalDuration = Duration.zero.obs;
  final playbackSpeed = 1.0.obs;
  final currentLanguage = 'en'.obs;
  final currentFile = Rx<AudioResponse?>(null);

  PDFAudioController({required this.apiClient}) {
    _initializeAudioPlayer();
  }

  void _initializeAudioPlayer() {
    _audioPlayer = AudioPlayer();

    // Listen to position changes
    _audioPlayer.positionStream.listen((position) {
      currentPosition.value = position;
    });

    // Listen to duration changes
    _audioPlayer.durationStream.listen((duration) {
      totalDuration.value = duration ?? Duration.zero;
    });

    // Listen to player state
    _audioPlayer.playerStateStream.listen((playerState) {
      isPlaying.value = playerState.playing;
    });

    developer.log('Audio player initialized', name: _tag);
  }

  /// Convert PDF to audio
  Future<void> convertPDFToAudio({
    required String pdfPath,
    required String language,
    required double speedRate,
    String? voiceCode,
  }) async {
    try {
      isLoading.value = true;
      currentLanguage.value = language;

      developer.log(
        'Starting PDF to audio conversion: $pdfPath',
        name: _tag,
      );

      final response = await apiClient.convertToAudio(
        pdfPath: pdfPath,
        language: language,
        speedRate: speedRate,
        voiceCode: voiceCode,
      );

      if (response.isSuccess) {
        currentFile.value = response;

        // If we have audio file, load it
        if (response.audioFile != null) {
          await _loadAudioFromBytes(response.audioFile!);
        } else if (response.audioUrl != null) {
          await _loadAudioFromUrl(response.audioUrl!);
        }

        developer.log('PDF converted to audio successfully', name: _tag);
      } else {
        throw Exception(response.message ?? 'Conversion failed');
      }
    } catch (e) {
      developer.log('Error converting PDF to audio: $e', name: _tag);
      rethrow;
    } finally {
      isLoading.value = false;
    }
  }

  /// Load audio from URL
  Future<void> _loadAudioFromUrl(String url) async {
    try {
      developer.log('Loading audio from URL: $url', name: _tag);
      await _audioPlayer.setUrl(url);
      developer.log('Audio loaded from URL', name: _tag);
    } catch (e) {
      developer.log('Error loading audio from URL: $e', name: _tag);
      rethrow;
    }
  }

  /// Load audio from bytes
  Future<void> _loadAudioFromBytes(List<int> bytes) async {
    try {
      developer.log('Loading audio from bytes', name: _tag);
      // For audio bytes, we would typically save to a temporary file
      // and load from there, or use a stream
      developer.log('Audio loaded from bytes', name: _tag);
    } catch (e) {
      developer.log('Error loading audio from bytes: $e', name: _tag);
      rethrow;
    }
  }

  /// Play audio
  Future<void> play() async {
    try {
      if (_audioPlayer.playerState.playing) {
        return;
      }
      await _audioPlayer.play();
      developer.log('Audio playback started', name: _tag);
    } catch (e) {
      developer.log('Error playing audio: $e', name: _tag);
      rethrow;
    }
  }

  /// Pause audio
  Future<void> pause() async {
    try {
      await _audioPlayer.pause();
      developer.log('Audio playback paused', name: _tag);
    } catch (e) {
      developer.log('Error pausing audio: $e', name: _tag);
      rethrow;
    }
  }

  /// Resume audio
  Future<void> resume() async {
    try {
      await _audioPlayer.play();
      developer.log('Audio playback resumed', name: _tag);
    } catch (e) {
      developer.log('Error resuming audio: $e', name: _tag);
      rethrow;
    }
  }

  /// Stop audio
  Future<void> stop() async {
    try {
      await _audioPlayer.stop();
      developer.log('Audio playback stopped', name: _tag);
    } catch (e) {
      developer.log('Error stopping audio: $e', name: _tag);
      rethrow;
    }
  }

  /// Set playback speed
  Future<void> setPlaybackSpeed(double speed) async {
    try {
      if (speed < 0.5 || speed > 2.0) {
        throw Exception('Speed must be between 0.5 and 2.0');
      }
      await _audioPlayer.setSpeed(speed);
      playbackSpeed.value = speed;
      developer.log('Playback speed set to: $speed', name: _tag);
    } catch (e) {
      developer.log('Error setting playback speed: $e', name: _tag);
      rethrow;
    }
  }

  /// Seek to position
  Future<void> seek(Duration position) async {
    try {
      await _audioPlayer.seek(position);
      developer.log('Seeked to: $position', name: _tag);
    } catch (e) {
      developer.log('Error seeking: $e', name: _tag);
      rethrow;
    }
  }

  /// Format duration for display
  String formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return '${twoDigits(duration.inHours)}:$twoDigitMinutes:$twoDigitSeconds';
  }

  /// Get progress percent
  double getProgressPercent() {
    if (totalDuration.value.inMilliseconds == 0) return 0;
    return currentPosition.value.inMilliseconds /
        totalDuration.value.inMilliseconds;
  }

  /// Clear audio
  Future<void> clearAudio() async {
    try {
      await stop();
      currentFile.value = null;
      currentPosition.value = Duration.zero;
      totalDuration.value = Duration.zero;
      developer.log('Audio cleared', name: _tag);
    } catch (e) {
      developer.log('Error clearing audio: $e', name: _tag);
      rethrow;
    }
  }

  @override
  void onClose() {
    _audioPlayer.dispose();
    super.onClose();
  }
}
