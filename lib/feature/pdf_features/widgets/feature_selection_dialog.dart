// Feature Selection Dialog
// Dialog to let users choose between Audio Conversion or Notes Generation

import 'package:book/core/constant/app_color.dart';
import 'package:flutter/material.dart';

typedef OnFeatureSelected = Function(String feature);

class FeatureSelectionDialog extends StatefulWidget {
  final OnFeatureSelected onFeatureSelected;
  final String pdfFileName;

  const FeatureSelectionDialog({
    super.key,
    required this.onFeatureSelected,
    required this.pdfFileName,
  });

  @override
  State<FeatureSelectionDialog> createState() => _FeatureSelectionDialogState();
}

class _FeatureSelectionDialogState extends State<FeatureSelectionDialog> {
  String _selectedLanguage = 'en';
  String _selectedDetailLevel = 'medium';
  double _audioSpeed = 1.0;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.cardBackground,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              const Text(
                'Choose Feature',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'File: ${widget.pdfFileName}',
                style: const TextStyle(color: Colors.grey, fontSize: 12),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 20),

              // Language Selection
              const Text(
                'Select Language',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: _buildLanguageButton('en', 'English')),
                  const SizedBox(width: 8),
                  Expanded(child: _buildLanguageButton('bn', 'বাংলা')),
                ],
              ),
              const SizedBox(height: 20),

              // Audio Speed Slider (for audio feature)
              const Text(
                'Audio Playback Speed',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              Column(
                children: [
                  Slider(
                    value: _audioSpeed,
                    min: 0.5,
                    max: 2.0,
                    divisions: 6,
                    label: '${_audioSpeed.toStringAsFixed(1)}x',
                    activeColor: Colors.orangeAccent,
                    onChanged: (value) {
                      setState(() => _audioSpeed = value);
                    },
                  ),
                  Text(
                    '${_audioSpeed.toStringAsFixed(1)}x speed',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Detail Level for Notes
              const Text(
                'Notes Detail Level',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  _buildDetailLevelButton('short', 'Short'),
                  _buildDetailLevelButton('medium', 'Medium'),
                  _buildDetailLevelButton('detailed', 'Detailed'),
                ],
              ),
              const SizedBox(height: 24),

              // Feature Buttons
              Row(
                children: [
                  Expanded(
                    child: _buildFeatureButton(
                      'Icons.audiotrack',
                      'Convert to\nAudio',
                      () => _selectFeature('audio'),
                      Colors.orangeAccent,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildFeatureButton(
                      'Icons.description',
                      'Generate\nNotes',
                      () => _selectFeature('notes'),
                      Colors.blueAccent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Cancel Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[700],
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageButton(String code, String label) {
    bool isSelected = _selectedLanguage == code;
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected ? Colors.orangeAccent : Colors.grey[800],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      onPressed: () => setState(() => _selectedLanguage = code),
      child: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.black : Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildDetailLevelButton(String level, String label) {
    bool isSelected = _selectedDetailLevel == level;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) =>
          setState(() => _selectedDetailLevel = selected ? level : ''),
      backgroundColor: Colors.grey[800],
      selectedColor: Colors.blueAccent,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.grey,
        fontWeight: FontWeight.bold,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }

  Widget _buildFeatureButton(
    String icon,
    String label,
    VoidCallback onPressed,
    Color color,
  ) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withOpacity(0.2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(vertical: 16),
        side: BorderSide(color: color),
      ),
      onPressed: onPressed,
      icon: Icon(
        icon == 'Icons.audiotrack' ? Icons.audiotrack : Icons.description,
        color: color,
      ),
      label: Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  void _selectFeature(String feature) {
    Navigator.pop(context);

    widget.onFeatureSelected(feature);
  }
}
