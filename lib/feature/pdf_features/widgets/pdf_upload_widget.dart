// PDF Upload Widget
// Widget for uploading PDF files in the chatbot

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:developer' as developer;

typedef OnPDFSelected = Function(String filePath);

class PDFUploadWidget extends StatefulWidget {
  final OnPDFSelected onPDFSelected;
  final bool isLoading;

  const PDFUploadWidget({
    super.key,
    required this.onPDFSelected,
    this.isLoading = false,
  });

  @override
  State<PDFUploadWidget> createState() => _PDFUploadWidgetState();
}

class _PDFUploadWidgetState extends State<PDFUploadWidget> {
  static const String _tag = 'PDFUploadWidget';

  bool _isPickingFile = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          leading: Icon(
            Icons.picture_as_pdf,
            color: Colors.redAccent,
            size: 32,
          ),
          title: const Text(
            'Upload PDF',
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          subtitle: const Text(
            'Select a book PDF to convert to audio or generate notes',
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
          onTap: widget.isLoading || _isPickingFile ? null : _pickPDF,
          enabled: !widget.isLoading && !_isPickingFile,
        ),
      ],
    );
  }

  Future<void> _pickPDF() async {
    try {
      setState(() => _isPickingFile = true);

      developer.log('Opening file picker', name: _tag);

      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        developer.log('PDF selected: ${file.name}', name: _tag);

        // Get file path
        if (file.path != null) {
          widget.onPDFSelected(file.path!);
        }
      } else {
        developer.log('No PDF selected', name: _tag);
      }
    } catch (e) {
      developer.log('Error picking PDF: $e', name: _tag);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error selecting PDF: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isPickingFile = false);
    }
  }
}
