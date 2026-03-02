// PDF Notes Controller
// Manages notes generation and state using GetX

import 'package:get/get.dart';
import 'package:book/feature/pdf_features/models/pdf_api_models.dart';
import 'package:book/feature/pdf_features/services/pdf_api_client.dart';
import 'dart:developer' as developer;

class PDFNotesController extends GetxController {
  final PDFApiClient apiClient;

  static const String _tag = 'PDFNotesController';

  // State
  final isLoading = false.obs;
  final currentNotes = Rx<NotesResponse?>(null);
  final currentLanguage = 'en'.obs;
  final currentDetailLevel = 'medium'.obs;
  final selectedNoteIndex = Rx<int?>(null);

  PDFNotesController({required this.apiClient});

  /// Generate notes from PDF
  Future<void> generateNotesFromPDF({
    required String pdfPath,
    required String language,
    required String detailLevel,
  }) async {
    try {
      isLoading.value = true;
      currentLanguage.value = language;
      currentDetailLevel.value = detailLevel;

      developer.log(
        'Starting notes generation: $pdfPath (level: $detailLevel)',
        name: _tag,
      );

      final response = await apiClient.generateNotes(
        pdfPath: pdfPath,
        language: language,
        detailLevel: detailLevel,
      );

      if (response.isSuccess) {
        currentNotes.value = response;
        developer.log(
          'Notes generated successfully. Count: ${response.notes.length}',
          name: _tag,
        );
      } else {
        throw Exception(response.message ?? 'Notes generation failed');
      }
    } catch (e) {
      developer.log('Error generating notes: $e', name: _tag);
      rethrow;
    } finally {
      isLoading.value = false;
    }
  }

  /// Select a note to view details
  void selectNote(int index) {
    if (currentNotes.value != null &&
        index >= 0 &&
        index < currentNotes.value!.notes.length) {
      selectedNoteIndex.value = index;
      developer.log('Selected note at index: $index', name: _tag);
    }
  }

  /// Get current selected note
  Note? getSelectedNote() {
    if (selectedNoteIndex.value == null || currentNotes.value == null) {
      return null;
    }
    return currentNotes.value!.notes[selectedNoteIndex.value!];
  }

  /// Get all notes
  List<Note> getAllNotes() {
    return currentNotes.value?.notes ?? [];
  }

  /// Get notes summary
  String? getSummary() {
    return currentNotes.value?.summary;
  }

  /// Clear notes
  void clearNotes() {
    currentNotes.value = null;
    selectedNoteIndex.value = null;
    developer.log('Notes cleared', name: _tag);
  }

  /// Export notes as text
  String exportNotesAsText() {
    final notes = getAllNotes();
    StringBuffer buffer = StringBuffer();

    for (var note in notes) {
      buffer.writeln('# ${note.heading}');
      buffer.writeln();
      buffer.writeln(note.content);
      buffer.writeln();

      if (note.keyPoints.isNotEmpty) {
        buffer.writeln('## Key Points:');
        for (var point in note.keyPoints) {
          buffer.writeln('- $point');
        }
        buffer.writeln();
      }

      buffer.writeln('---');
      buffer.writeln();
    }

    if (currentNotes.value?.summary != null) {
      buffer.writeln('## Summary');
      buffer.writeln(currentNotes.value!.summary);
    }

    return buffer.toString();
  }
}
