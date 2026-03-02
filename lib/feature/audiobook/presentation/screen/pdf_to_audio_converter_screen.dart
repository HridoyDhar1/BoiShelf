import 'dart:io';
import 'package:book/core/constant/app_color.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:just_audio/just_audio.dart';

import '../../data/pdf_to_audio_service.dart';
import '../../data/audiobook_model.dart';

class PdfToAudioConverterScreen extends StatefulWidget {
  static const String name = '/pdf_to_audio_converter';

  const PdfToAudioConverterScreen({super.key});

  @override
  State<PdfToAudioConverterScreen> createState() =>
      _PdfToAudioConverterScreenState();
}

class _PdfToAudioConverterScreenState extends State<PdfToAudioConverterScreen> {
  final PdfToAudioService _service = PdfToAudioService();
  final _auth = Supabase.instance.client.auth;
  late AudioPlayer _audioPlayer;

  File? _selectedPdf;
  File? _coverImage;
  String _selectedNarrator = 'Scholarly Sarah';
  double _playbackSpeed = 1.5;
  String _extractedText = '';
  bool _showTranscriptPreview = false;
  bool _isPlayingAudio = false;
  bool _isLoadingAudio = false;
  Duration _audioDuration = Duration.zero;
  Duration _audioPosition = Duration.zero;

  final List<NarratorVoice> _narrators = [
    NarratorVoice(
      id: '1',
      name: 'Scholarly Sarah',
      imageUrl: 'https://via.placeholder.com/150?text=Sarah',
      description: 'Professional and clear',
    ),
    NarratorVoice(
      id: '2',
      name: 'British Prof',
      imageUrl: 'https://via.placeholder.com/150?text=Prof',
      description: 'Distinguished academic',
    ),
    NarratorVoice(
      id: '3',
      name: 'Academic Emma',
      imageUrl: 'https://via.placeholder.com/150?text=Emma',
      description: 'Engaging and smooth',
    ),
    NarratorVoice(
      id: '4',
      name: 'Deep James',
      imageUrl: 'https://via.placeholder.com/150?text=James',
      description: 'Rich and authoritative',
    ),
  ];

  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();

    // Listen to player state changes
    _audioPlayer.playerStateStream.listen((playerState) {
      setState(() {
        _isPlayingAudio = playerState.playing;
      });
    });

    // Listen to position changes
    _audioPlayer.positionStream.listen((position) {
      setState(() {
        _audioPosition = position;
      });
    });

    // Listen to duration changes
    _audioPlayer.durationStream.listen((duration) {
      setState(() {
        _audioDuration = duration ?? Duration.zero;
      });
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _titleController.dispose();
    _authorController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickPdf() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result != null && result.files.isNotEmpty) {
        final pdfFile = File(result.files.first.path!);
        setState(() => _selectedPdf = pdfFile);

        // Extract text
        final text = await _service.extractTextFromPdf(pdfFile);
        setState(() => _extractedText = text);

        Get.snackbar(
          'Success',
          'PDF selected: ${result.files.first.name}',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to pick PDF: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> _playAudio() async {
    if (_extractedText.isEmpty) {
      Get.snackbar(
        'Error',
        'Please extract text from PDF first',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    try {
      // If already playing, pause instead
      if (_isPlayingAudio) {
        await _audioPlayer.pause();
        return;
      }

      // If paused, resume
      if (_audioPosition.inSeconds > 0) {
        await _audioPlayer.play();
        return;
      }

      // First time playing - convert and play
      setState(() => _isLoadingAudio = true);

      final audioPath = await _service.convertPdfToAudio(
        _selectedPdf!,
        _extractedText,
        _selectedNarrator,
        _playbackSpeed,
      );

      await _audioPlayer.setAudioSource(AudioSource.uri(Uri.parse(audioPath)));
      await _audioPlayer.setSpeed(_playbackSpeed);
      await _audioPlayer.play();

      Get.snackbar(
        'Success',
        'Now playing audio',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to play audio: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      setState(() => _isLoadingAudio = false);
    }
  }

  Future<void> _convertAndSave() async {
    if (_selectedPdf == null) {
      Get.snackbar(
        'Error',
        'Please select a PDF file',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (_titleController.text.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter a title',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    Get.dialog(
      Dialog(
        child: Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              const Text(
                'Converting PDF to Audio...',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'This may take a few minutes',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );

    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      // Convert audio
      final audioFileName = await _service.convertPdfToAudio(
        _selectedPdf!,
        _extractedText,
        _selectedNarrator,
        _playbackSpeed,
      );

      // Create mock audio file
      final audioFile = File('${_selectedPdf!.parent.path}/$audioFileName.mp3');
      await audioFile.writeAsBytes([0xFF, 0xFB]);

      // Upload audio
      final audioUrl = await _service.uploadAudioToStorage(audioFile, user.id);

      // Upload cover if provided
      String coverUrl = '';
      if (_coverImage != null) {
        coverUrl = await _service.uploadCoverImage(_coverImage!, user.id);
      }

      // Create audiobook record
      await _service.createAudiobook(
        title: _titleController.text,
        author: _authorController.text.isEmpty
            ? 'Unknown Author'
            : _authorController.text,
        description: _descriptionController.text,
        audioUrl: audioUrl,
        pdfUrl: _selectedPdf!.path,
        coverImageUrl: coverUrl,
        isPremium: false,
        price: 0,
        duration: 3600,
        genres: [],
        language: 'English',
        uploaderName: (user.userMetadata?['name'] as String?) ?? 'Anonymous',
        uploaderImage: (user.userMetadata?['avatar_url'] as String?) ?? '',
        narratorVoice: _selectedNarrator,
        extractedText: _extractedText,
      );

      Get.back();
      Get.back();

      Get.snackbar(
        'Success',
        'Audiobook created successfully!',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.back();
      Get.snackbar(
        'Error',
        'Failed: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF2A1B12),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'Audio Converter',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF3D2817), Color(0xFF2A1B12)],
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 24),

              // Currently Selected
              if (_selectedPdf != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'CURRENTLY SELECTED',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFFF9800),
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey[900],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _titleController.text.isEmpty
                                        ? 'Advanced Macroeconomics'
                                        : _titleController.text,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'PDF • 312 pages • 8.4 MB',
                                    style: TextStyle(
                                      color: Colors.grey[500],
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: _pickPdf,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.grey[800],
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'Change',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Convert Button
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: () async {
                            final text = await _service.extractTextFromPdf(
                              _selectedPdf!,
                            );
                            setState(() => _extractedText = text);
                            setState(() => _showTranscriptPreview = true);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFF9800),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.music_note, color: Colors.white),
                              SizedBox(width: 12),
                              Text(
                                'Convert to Audio',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: GestureDetector(
                    onTap: _pickPdf,
                    child: Container(
                      width: double.infinity,
                      height: 180,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.kAccentColor,
                          width: 2,
                        ),
                        color: Colors.grey[900],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.picture_as_pdf,
                            size: 48,
                            color: Color(0xFFFF9800),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Select PDF to Convert',
                            style: TextStyle(
                              color: Colors.grey[400],
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              // Narrator Voice
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Narrator Voice',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        TextButton(
                          onPressed: () {},
                          child: Text(
                            'View all',
                            style: TextStyle(
                              color: AppColors.kAccentColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 120,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _narrators.length,
                        itemBuilder: (context, index) {
                          final narrator = _narrators[index];
                          final isSelected = _selectedNarrator == narrator.name;
                          return Padding(
                            padding: const EdgeInsets.only(right: 16.0),
                            child: GestureDetector(
                              onTap: () {
                                setState(
                                  () => _selectedNarrator = narrator.name,
                                );
                              },
                              child: Column(
                                children: [
                                  Container(
                                    width: 80,
                                    height: 80,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: isSelected
                                            ? AppColors.kAccentColor
                                            : Colors.grey[700]!,
                                        width: 3,
                                      ),
                                      image: DecorationImage(
                                        image: NetworkImage(narrator.imageUrl),
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.play_arrow,
                                      color: Colors.white,
                                      size: 24,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  SizedBox(
                                    width: 80,
                                    child: Text(
                                      narrator.name.split(' ').last,
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Playback Speed
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.kAccentColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Playback Speed',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [1.0, 1.5, 2.0].map((speed) {
                          final isSelected = _playbackSpeed == speed;
                          return GestureDetector(
                            onTap: () {
                              setState(() => _playbackSpeed = speed);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.kAccentColor
                                    : Colors.grey[800],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${speed}x',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      // Audio visualization
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: List.generate(
                          5,
                          (index) => Container(
                            width: 4,
                            height: 24 - (index * 4).toDouble(),
                            decoration: BoxDecoration(
                              color: index < 3
                                  ? AppColors.kAccentColor
                                  : Colors.grey[700],
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Transcript Preview
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Transcript Preview',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey[900],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _extractedText.isEmpty
                            ? 'Chapter 4: The Solow Growth Model. The Solow model was developed as an attempt to explain the stylized facts of economic growth. It focuses on the role of capital accumulation, labor force growth, and technological progress in determining the level and growth of a nation\'s output.'
                            : _extractedText.length > 300
                            ? '${_extractedText.substring(0, 300)}...'
                            : _extractedText,
                        style: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 12,
                          height: 1.6,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Listen Now Button
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _isLoadingAudio ? null : _playAudio,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.kAccentColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _isLoadingAudio
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  )
                                : Icon(
                                    _isPlayingAudio
                                        ? Icons.pause
                                        : Icons.play_arrow,
                                    color: Colors.white,
                                  ),
                            const SizedBox(width: 12),
                            Text(
                              _isLoadingAudio
                                  ? 'Preparing Audio...'
                                  : _isPlayingAudio
                                  ? 'Pause Audio'
                                  : 'Listen Now',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Audio Progress Bar (if playing)
                    if (_isPlayingAudio || _audioPosition.inSeconds > 0)
                      Column(
                        children: [
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.grey[900],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              children: [
                                SliderTheme(
                                  data: SliderThemeData(
                                    trackHeight: 4,
                                    thumbShape: const RoundSliderThumbShape(
                                      enabledThumbRadius: 6,
                                    ),
                                  ),
                                  child: Slider(
                                    value: _audioPosition.inSeconds.toDouble(),
                                    max: _audioDuration.inSeconds > 0
                                        ? _audioDuration.inSeconds.toDouble()
                                        : 1,
                                    activeColor: AppColors.kAccentColor,
                                    inactiveColor: Colors.grey[700],
                                    onChanged: (value) async {
                                      await _audioPlayer.seek(
                                        Duration(seconds: value.toInt()),
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${_audioPosition.inMinutes}:${(_audioPosition.inSeconds % 60).toString().padLeft(2, '0')}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[400],
                                      ),
                                    ),
                                    Text(
                                      '${_audioDuration.inMinutes}:${(_audioDuration.inSeconds % 60).toString().padLeft(2, '0')}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[400],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 12),

                    // Save to Library Button
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: OutlinedButton(
                        onPressed: _convertAndSave,
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(
                            color: AppColors.kAccentColor,
                            width: 2,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.bookmark_outline,
                              color: Color(0xFFFF9800),
                            ),
                            SizedBox(width: 12),
                            Text(
                              'Save to Audio Library',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Color(0xFFFF9800),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
