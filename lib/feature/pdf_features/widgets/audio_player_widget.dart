// Audio Player Widget
// Complete audio player widget for playing PDF audiobooks

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:book/feature/pdf_features/controllers/pdf_audio_controller.dart';

class AudioPlayerWidget extends StatelessWidget {
  final PDFAudioController controller;

  const AudioPlayerWidget({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[800]!),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Title
          const Text(
            'Audio Player',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 16),

          // Progress bar
          Obx(
            () => Column(
              children: [
                SliderTheme(
                  data: SliderThemeData(
                    trackHeight: 4,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 8,
                    ),
                    overlayShape: const RoundSliderOverlayShape(
                      overlayRadius: 12,
                    ),
                  ),
                  child: Slider(
                    value: controller.getProgressPercent(),
                    onChanged: (value) {
                      final newPosition = Duration(
                        milliseconds:
                            (value *
                                    controller
                                        .totalDuration
                                        .value
                                        .inMilliseconds)
                                .toInt(),
                      );
                      controller.seek(newPosition);
                    },
                    activeColor: Colors.orangeAccent,
                    inactiveColor: Colors.grey[700],
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      controller.formatDuration(
                        controller.currentPosition.value,
                      ),
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                    Text(
                      controller.formatDuration(controller.totalDuration.value),
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Playback controls
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Rewind 10s
              IconButton(
                icon: const Icon(Icons.replay_10, color: Colors.orangeAccent),
                onPressed: () {
                  final newPosition =
                      controller.currentPosition.value -
                      const Duration(seconds: 10);
                  controller.seek(
                    newPosition.isNegative ? Duration.zero : newPosition,
                  );
                },
              ),
              const SizedBox(width: 8),

              // Play/Pause button
              Obx(
                () => Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.orangeAccent,
                  ),
                  child: IconButton(
                    icon: Icon(
                      controller.isPlaying.value
                          ? Icons.pause
                          : Icons.play_arrow,
                      color: Colors.black,
                      size: 32,
                    ),
                    onPressed: () {
                      if (controller.isPlaying.value) {
                        controller.pause();
                      } else {
                        controller.play();
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Forward 10s
              IconButton(
                icon: const Icon(Icons.forward_10, color: Colors.orangeAccent),
                onPressed: () {
                  final newPosition =
                      controller.currentPosition.value +
                      const Duration(seconds: 10);
                  if (newPosition <= controller.totalDuration.value) {
                    controller.seek(newPosition);
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Speed control
          Obx(
            () => Column(
              children: [
                Text(
                  'Playback Speed: ${controller.playbackSpeed.value.toStringAsFixed(1)}x',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildSpeedButton(controller, 0.5, '0.5x'),
                    _buildSpeedButton(controller, 1.0, '1x'),
                    _buildSpeedButton(controller, 1.5, '1.5x'),
                    _buildSpeedButton(controller, 2.0, '2x'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Language and clear button
          Row(
            children: [
              Expanded(
                child: Obx(
                  () => Text(
                    'Language: ${controller.currentLanguage.value == 'en' ? 'English' : 'বাংলা'}',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ),
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.close, size: 16),
                label: const Text('Clear'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[700],
                ),
                onPressed: () => controller.clearAudio(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSpeedButton(
    PDFAudioController controller,
    double speed,
    String label,
  ) {
    return Obx(
      () => ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: controller.playbackSpeed.value == speed
              ? Colors.orangeAccent
              : Colors.grey[700],
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onPressed: () => controller.setPlaybackSpeed(speed),
        child: Text(
          label,
          style: TextStyle(
            color: controller.playbackSpeed.value == speed
                ? Colors.black
                : Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
