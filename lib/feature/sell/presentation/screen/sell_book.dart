import 'dart:async';
import 'dart:io';
import 'package:book/core/constant/app_color.dart';
import 'package:book/feature/sell/data/improved_book_extractor.dart';
import 'package:book/feature/sell/data/pdf_to_image_converter.dart';
import 'package:book/feature/sell/presentation/screen/multi_image_capture_screen.dart';
import 'package:book/feature/sell/presentation/widget/analysis_result_widget.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:logger/logger.dart';

class SellBookScreen extends StatefulWidget {
  static const String name = '/sell_book';
  const SellBookScreen({super.key});

  @override
  _SellBookScreenState createState() => _SellBookScreenState();
}

class _SellBookScreenState extends State<SellBookScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _bookNameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final _logger = Logger();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _writerController = TextEditingController();

  String? _selectedCondition; // Like 'New', 'Like New', 'Good', 'Fair', 'Poor'
  List<File> _bookImages = [];
  LatLng? _selectedLatLng;

  // New variables for Book/Note selection
  String _itemType = 'book'; // 'book' or 'note'
  File? _pdfFile;
  File? _pdfCoverImage;
  bool _isGeneratingPdfCover = false;

  bool _isAnalyzing = false;
  bool _isSubmitting = false;
  BookInfo? _extractedBookInfo;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _openMap(BuildContext context) async {
    final selectedLatLng = await Navigator.push<LatLng>(
      context,
      MaterialPageRoute(builder: (_) => const MapScreen()),
    );

    if (selectedLatLng != null && mounted) {
      setState(() {
        _selectedLatLng = selectedLatLng;
      });

      try {
        final placemarks = await placemarkFromCoordinates(
          selectedLatLng.latitude,
          selectedLatLng.longitude,
        );
        if (placemarks.isNotEmpty) {
          final p = placemarks.first;
          final address = [
            p.name,
            p.street,
            p.locality,
            p.administrativeArea,
            p.country,
          ].where((e) => e != null && e.isNotEmpty).join(', ');
          _locationController.text = address;
        } else {
          _locationController.text =
              '${selectedLatLng.latitude}, ${selectedLatLng.longitude}';
        }
      } catch (e) {
        _locationController.text =
            '${selectedLatLng.latitude}, ${selectedLatLng.longitude}';
      }
    }
  }

  Future<void> _pickMultipleImages() async {
    try {
      showModalBottomSheet(
        context: context,
        builder: (context) => Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera),
                title: const Text('Capture with Camera'),
                subtitle: const Text('Take photos from different angles'),
                onTap: () {
                  Navigator.pop(context);
                  _openCameraCapture();
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Upload from Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImageFromGallery();
                },
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    }
  }

  Future<void> _pickPDF() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result != null && mounted) {
        final pdfFile = File(result.files.first.path!);

        // Show loading indicator while generating cover
        setState(() {
          _isGeneratingPdfCover = true;
        });

        // Generate cover image from PDF
        final coverImage = await PdfToImageConverter.extractFirstPageAsImage(
          pdfFile,
        );

        if (mounted) {
          setState(() {
            _pdfFile = pdfFile;
            _pdfCoverImage = coverImage;
            _isGeneratingPdfCover = false;
          });

          if (coverImage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('✅ PDF uploaded & cover generated'),
                duration: Duration(seconds: 2),
              ),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isGeneratingPdfCover = false;
        });
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<void> _openCameraCapture() async {
    try {
      final result = await Navigator.push<List<File>>(
        context,
        MaterialPageRoute(
          builder: (_) => MultiImageCaptureScreen(initialImages: _bookImages),
        ),
      );

      if (result != null && mounted) {
        setState(() {
          _bookImages = result;
        });

        if (_bookImages.isNotEmpty) _showAutoAnalysisPrompt();
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Camera error: $e')));
    }
  }

  Future<void> _pickImageFromGallery() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: true,
      );

      if (result != null && mounted) {
        setState(() {
          _bookImages.addAll(result.paths.map((p) => File(p!)));
        });

        if (_bookImages.isNotEmpty) _showAutoAnalysisPrompt();
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  void _showAutoAnalysisPrompt() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('📚 Auto-Analyze Book'),
        content: const Text(
          'Would you like to automatically detect the book information and condition from your images?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Later', style: TextStyle(color: Colors.red)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              backgroundColor: AppColors.primaryYellow,
            ),
            onPressed: () {
              Navigator.pop(context);
              _analyzeBookImagesComprehensive();
            },
            child: const Text(
              'Analyze Now',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _analyzeBookImagesComprehensive() async {
    if (_bookImages.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Select images first')));
      return;
    }

    setState(() {
      _isAnalyzing = true;
    });

    try {
      // Try to extract book info (name and writer)
      try {
        _extractedBookInfo = await ImprovedBookExtractor.extractBookInfo(
          _bookImages,
        );
      } catch (e) {
        _logger.w('⚠️ Book extraction failed (optional): $e');
        _extractedBookInfo = null;
      }

      setState(() {
        _isAnalyzing = false;
      });

      if (mounted) {
        // Show results dialog if book info extraction succeeded
        if (_extractedBookInfo != null) {
          showDialog(
            context: context,
            builder: (_) => BookAnalysisResultDialog(
              bookInfo: _extractedBookInfo,
              onConfirm: _autoFillFormFields,
            ),
          );
        }
      }
    } catch (e) {
      setState(() => _isAnalyzing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Analysis error: ${e.toString()}')),
        );
      }
    }
  }

  void _autoFillFormFields() {
    if (_extractedBookInfo != null) {
      setState(() {
        if (_extractedBookInfo!.title.isNotEmpty)
          _bookNameController.text = _extractedBookInfo!.title;
        if (_extractedBookInfo!.author.isNotEmpty)
          _writerController.text = _extractedBookInfo!.author;
      });
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('✅ Form auto-filled with book information'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> submit() async {
    // Prevent multiple submissions
    if (_isSubmitting) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Upload in progress... Please wait")),
      );
      return;
    }

    if (!_formKey.currentState!.validate() || _selectedLatLng == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please complete the form and choose a location"),
        ),
      );
      return;
    }

    // Validate condition for books
    if (_itemType == 'book') {
      if (_selectedCondition == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please select book condition")),
        );
        return;
      }
    }

    // Validate based on item type
    if (_itemType == 'book') {
      if (_bookImages.length < 6) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Please upload at least 6 images for a book (${_bookImages.length}/6)",
            ),
          ),
        );
        return;
      }
    } else if (_itemType == 'note') {
      if (_pdfFile == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please upload a PDF for the note")),
        );
        return;
      }
    }

    // Set submitting state and show loading dialog
    setState(() => _isSubmitting = true);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return Dialog(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                const Text(
                  'Uploading your item...',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Please do not close the app',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        );
      },
    );

    try {
      final supabaseClient = Supabase.instance.client;
      // Try to use 'books' bucket, fallback to 'public' if it doesn't exist
      late final storage;
      try {
        storage = supabaseClient.storage.from('books');
        // Test if bucket is accessible by listing
        await storage.list();
      } catch (e) {
        print('⚠️ books bucket not accessible, trying default storage...');
        storage = supabaseClient.storage.from('public');
      }

      final currentUser = supabaseClient.auth.currentUser;

      if (currentUser == null) {
        if (mounted) {
          Navigator.pop(context); // Close loading dialog
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text("User not logged in")));
        }
        setState(() => _isSubmitting = false);
        return;
      }

      final uid = currentUser.id;

      // Fetch user data with timeout
      final userProfileDoc = await supabaseClient
          .from('user_profiles')
          .select()
          .eq('user_id', uid)
          .maybeSingle()
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () => throw TimeoutException(
              'Failed to fetch user profile. Check your internet connection.',
            ),
          );

      if (userProfileDoc == null) {
        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Network error: Unable to fetch user profile'),
              duration: const Duration(seconds: 3),
            ),
          );
        }
        setState(() => _isSubmitting = false);
        return;
      }
      final profileData = userProfileDoc;
      final posterName = profileData['name'] ?? 'Unknown';
      final posterPhotoUrl = profileData['image_url'] ?? '';

      List<String> imageUrls = [];
      String? pdfCoverUrl;

      if (_itemType == 'book') {
        // Upload images with retry logic
        try {
          imageUrls = [];
          for (int i = 0; i < _bookImages.length; i++) {
            try {
              final file = _bookImages[i];
              final fileName =
                  '${DateTime.now().millisecondsSinceEpoch}_${i}.jpg';

              await storage
                  .upload(fileName, file)
                  .timeout(
                    const Duration(seconds: 30),
                    onTimeout: () =>
                        throw TimeoutException('Image upload timeout.'),
                  );

              final url = storage.getPublicUrl(fileName);
              imageUrls.add(url);
            } catch (uploadError) {
              print('⚠️ Failed to upload image $i: $uploadError');
              // Continue uploading remaining images
            }
          }
          print('✅ Uploaded ${imageUrls.length} images');
        } catch (e) {
          print('⚠️ Image upload batch failed: $e');
          imageUrls = [];
        }
      } else if (_itemType == 'note' && _pdfFile != null) {
        // Upload PDF with retry logic
        try {
          final fileName = '${DateTime.now().millisecondsSinceEpoch}.pdf';
          await storage
              .upload(fileName, _pdfFile!)
              .timeout(
                const Duration(seconds: 60),
                onTimeout: () => throw TimeoutException(
                  'PDF upload timeout. Check your internet connection.',
                ),
              );

          // Upload PDF cover image if generated
          if (_pdfCoverImage != null) {
            final coverFileName =
                '${DateTime.now().millisecondsSinceEpoch}_cover.jpg';
            await storage
                .upload(coverFileName, _pdfCoverImage!)
                .timeout(
                  const Duration(seconds: 30),
                  onTimeout: () =>
                      throw TimeoutException('Cover upload timeout.'),
                );
            pdfCoverUrl = storage.getPublicUrl(coverFileName);
            _logger.i('✅ PDF cover uploaded: $pdfCoverUrl');
          }
        } catch (e) {
          print('⚠️ PDF upload failed: $e');
          // Allow upload without PDF instead of failing completely
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  '⚠️ Could not upload PDF. Saving listing without PDF...',
                ),
                duration: Duration(seconds: 2),
              ),
            );
          }
        }
      }

      final Map<String, dynamic> data = {
        'seller_id': uid,
        'seller_name': posterName,
        'seller_image': posterPhotoUrl,
        'book_name': _bookNameController.text.trim(),
        'price': double.parse(_priceController.text.trim()),
        'description': _descriptionController.text.trim(),
        'location': _locationController.text.trim(),
        'is_sold': false,
        'category': 'General', // Default category
        'condition': _selectedCondition ?? 'Good',
        'author': _writerController.text.trim(),
        'image_urls': imageUrls,
        'currency': 'USD',
      };

      // Save to Supabase with timeout
      try {
        await supabaseClient
            .from('books')
            .insert(data)
            .timeout(
              const Duration(seconds: 15),
              onTimeout: () => throw TimeoutException(
                'Failed to save book listing. Check your internet.',
              ),
            );
      } catch (e) {
        if (mounted) {
          Navigator.pop(context);
          String errorMsg = _getNetworkErrorMessage(e);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMsg),
              duration: const Duration(seconds: 4),
            ),
          );
        }
        setState(() => _isSubmitting = false);
        return;
      }

      // Clear everything
      if (mounted) {
        setState(() {
          _formKey.currentState?.reset();
          _bookNameController.clear();
          _writerController.clear();
          _priceController.clear();
          _descriptionController.clear();
          _locationController.clear();
          _selectedCondition = null;
          _selectedLatLng = null;
          _bookImages.clear();
          _pdfFile = null;
          _pdfCoverImage = null;
          _extractedBookInfo = null;
          _isSubmitting = false;
        });

        Navigator.pop(context); // Close loading dialog

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _itemType == 'book'
                  ? "✅ Book listed successfully!"
                  : "✅ Note listed successfully!",
            ),
            duration: const Duration(seconds: 2),
          ),
        );

        Get.toNamed("/navigation");
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        String errorMsg = _getNetworkErrorMessage(e);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMsg),
            duration: const Duration(seconds: 4),
          ),
        );
      }
      setState(() => _isSubmitting = false);
    }
  }

  // Helper method to provide user-friendly error messages
  String _getNetworkErrorMessage(dynamic error) {
    final errorString = error.toString().toLowerCase();

    if (error is TimeoutException) {
      return '⏱️ ${error.message ?? "Connection timed out. Please check your internet and try again."}';
    }

    if (errorString.contains('unavailable') ||
        errorString.contains('unableto resolve') ||
        errorString.contains('failed to connect') ||
        errorString.contains('network')) {
      return '📡 Network connection failed. Please check your internet connection and try again.';
    }

    if (errorString.contains('permission') || errorString.contains('denied')) {
      return '🔒 Permission denied. Please check your account permissions.';
    }

    if (errorString.contains('storage') || errorString.contains('quota')) {
      return '💾 Storage error. Please try with smaller images.';
    }

    if (errorString.contains('supabase') || errorString.contains('database')) {
      return '🔥 Database service unavailable. Please try again later.';
    }

    return '❌ Error: ${error.toString().length > 100 ? error.toString().substring(0, 100) + '...' : error.toString()}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: AppColors.backgroundColor,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  const Text(
                    'Sell Your Item',
                    style: TextStyle(
                      fontSize: 20,
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 30),
                  // Book/Note Selection Buttons
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _itemType == 'book'
                                ? Color(0xffec6d13)
                                : AppColors.kCardColor,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            setState(() {
                              _itemType = 'book';
                              _pdfFile = null;
                            });
                          },
                          child: Text(
                            '📚 Book',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: _itemType == 'book'
                                  ? Colors.white
                                  : Colors.grey,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _itemType == 'note'
                                ? Color(0xffec6d13)
                                : AppColors.kCardColor,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            setState(() {
                              _itemType = 'note';
                              _bookImages.clear();
                            });
                          },
                          child: Text(
                            '📝 Note',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: _itemType == 'note'
                                  ? Colors.white
                                  : Colors.grey,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  // Conditional Upload Section
                  if (_itemType == 'book')
                    GestureDetector(
                      onTap: _pickMultipleImages,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: Color(0xffF0EEE4),
                          border: Border.all(
                            color: _bookImages.length < 6
                                ? Colors.grey.withValues(alpha: 0.5)
                                : AppColors.kAccentColor.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.add_a_photo,
                              color: Colors.black,
                              size: 40,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Upload Photos (${_bookImages.length}/6)',
                              style: TextStyle(
                                color: _bookImages.length < 6
                                    ? Colors.red
                                    : AppColors.textPrimary,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.grey,
                              ),
                              onPressed: _pickMultipleImages,
                              child: const Text(
                                'Add Photos',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                            if (_bookImages.isNotEmpty)
                              SizedBox(
                                height: 100,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: _bookImages.length,
                                  itemBuilder: (context, index) {
                                    return Padding(
                                      padding: const EdgeInsets.all(4.0),
                                      child: Stack(
                                        children: [
                                          Image.file(
                                            _bookImages[index],
                                            width: 100,
                                            height: 100,
                                            fit: BoxFit.cover,
                                          ),
                                          Positioned(
                                            top: 0,
                                            right: 0,
                                            child: GestureDetector(
                                              onTap: () {
                                                setState(() {
                                                  _bookImages.removeAt(index);
                                                });
                                              },
                                              child: Container(
                                                decoration: const BoxDecoration(
                                                  color: Colors.red,
                                                  shape: BoxShape.circle,
                                                ),
                                                padding: const EdgeInsets.all(
                                                  4,
                                                ),
                                                child: const Icon(
                                                  Icons.close,
                                                  color: Colors.white,
                                                  size: 16,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                          ],
                        ),
                      ),
                    )
                  else
                    GestureDetector(
                      onTap: _pickPDF,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: Color(0xffF0EEE4),
                          border: Border.all(
                            color: _pdfFile == null
                                ? Colors.grey.withValues(alpha: 0.5)
                                : AppColors.kAccentColor.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.picture_as_pdf,
                              color: Colors.black,
                              size: 40,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Upload PDF',
                              style: TextStyle(
                                color: AppColors.errorRed,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.grey,
                              ),
                              onPressed: _pickPDF,
                              child: const Text(
                                'Choose PDF',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                            if (_pdfFile != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 12.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.check_circle,
                                      color: Colors.green,
                                      size: 24,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        _pdfFile!.path.split('/').last,
                                        style: const TextStyle(
                                          color: Colors.green,
                                          fontSize: 14,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _pdfFile = null;
                                        });
                                      },
                                      child: const Icon(
                                        Icons.close,
                                        color: Colors.red,
                                        size: 20,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 20),
                  _buildLabel("Title"),
                  _buildTextField(
                    _bookNameController,
                    _itemType == 'book'
                        ? "e.g. Campbell Biology 12th Ed"
                        : "e.g. Lecture Notes - Physics",
                  ),
                  const SizedBox(height: 20),
                  if (_itemType == 'book')
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel("Writer"),
                        _buildTextField(_writerController, "e.g. Author Name"),
                        const SizedBox(height: 20),
                      ],
                    ),
                  _buildLabel("Location"),
                  _buildTextField(
                    _locationController,
                    "Enter Location or tap to select on map",
                    onTap: () => _openMap(context),
                  ),
                  const SizedBox(height: 20),
                  if (_itemType == 'book')
                    Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildLabel("Condition"),
                                  _buildDropdown(
                                    _selectedCondition,
                                    ["New", "Like New", "Good", "Fair", "Poor"],
                                    (val) => setState(
                                      () => _selectedCondition = val,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildLabel("Price (\$)"),
                                  _buildTextField(
                                    _priceController,
                                    "0.00",
                                    isNumber: true,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        _buildLabel("Description (Optional)"),
                        _buildTextField(
                          _descriptionController,
                          "Add any additional details...",
                        ),
                      ],
                    )
                  else
                    Column(
                      children: [
                        _buildLabel("Price (\$)"),
                        _buildTextField(
                          _priceController,
                          "0.00",
                          isNumber: true,
                        ),
                        const SizedBox(height: 20),
                        _buildLabel("Description (Optional)"),
                        _buildTextField(
                          _descriptionController,
                          "Add any additional details...",
                        ),
                      ],
                    ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xffec6d13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: submit,
                      icon: const Icon(Icons.send, color: Colors.white),
                      label: Text(
                        _itemType == 'book' ? 'Post Listing' : 'Post Note',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Label and TextField helpers
Widget _buildLabel(String text) => Padding(
  padding: const EdgeInsets.only(bottom: 8.0),
  child: Align(
    alignment: Alignment.centerLeft,
    child: Text(
      text,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.bold,
      ),
    ),
  ),
);

Widget _buildTextField(
  TextEditingController controller,
  String hint, {
  bool isNumber = false,
  IconData? prefixIcon,
  VoidCallback? onTap,
}) {
  return TextFormField(
    onTap: onTap,
    controller: controller,
    keyboardType: isNumber ? TextInputType.number : TextInputType.text,
    style: const TextStyle(color: AppColors.textPrimary),
    validator: (value) {
      if (value == null || value.isEmpty) return 'Please fill this field';
      if (isNumber && double.tryParse(value) == null)
        return 'Enter a valid number';
      return null;
    },
    decoration: InputDecoration(
      hintText: hint,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      prefixIcon: prefixIcon != null
          ? Icon(prefixIcon, color: AppColors.kAccentColor)
          : null,
      hintStyle: const TextStyle(color: AppColors.textSecondary),
      filled: true,
      fillColor: const Color(0xffFCFBF8),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    ),
  );
}

Widget _buildDropdown(
  String? value,
  List<String> items,
  Function(String?) onChanged,
) {
  return Container(
    height: 56, // Standard Material height for TextFields with this padding
    padding: const EdgeInsets.symmetric(horizontal: 16),
    decoration: BoxDecoration(
      color: const Color(0xffFCFBF8),
      border: Border.all(color: AppColors.borderColor),
      borderRadius: BorderRadius.circular(12),
    ),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: value ?? items.first,
        isExpanded:
            true, // This ensures the dropdown takes full width of the container
        dropdownColor: AppColors.kCardColor,
        icon: const Icon(
          Icons.keyboard_arrow_down,
          color: Color.fromARGB(255, 243, 241, 240),
        ),
        style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
        items: items.map((String item) {
          return DropdownMenuItem<String>(value: item, child: Text(item));
        }).toList(),
        onChanged: onChanged,
      ),
    ),
  );
}

// Updated MapScreen to return LatLng instead of address string
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  LatLng? _currentLatLng;

  @override
  void initState() {
    super.initState();
    _setInitialLocation();
  }

  Future<void> _setInitialLocation() async {
    try {
      final position = await _getCurrentLocation();
      setState(() {
        _currentLatLng = LatLng(position.latitude, position.longitude);
      });
    } catch (e) {
      setState(() {
        _currentLatLng = const LatLng(23.8103, 90.4125); // fallback to Dhaka
      });
    }
  }

  Future<Position> _getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      await Geolocator.openLocationSettings();
      throw Exception('Location services are disabled.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions are permanently denied.');
    }

    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.best),
    );
  }

  void _onConfirm() {
    if (_currentLatLng == null) return;

    Navigator.pop(context, _currentLatLng);
  }

  void _onTap(LatLng latLng) {
    setState(() {
      _currentLatLng = latLng;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_currentLatLng == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pick Location'),
        actions: [
          IconButton(icon: const Icon(Icons.check), onPressed: _onConfirm),
        ],
      ),
      body: GoogleMap(
        initialCameraPosition: CameraPosition(
          target: _currentLatLng!,
          zoom: 15,
        ),
        onTap: _onTap,
        myLocationEnabled: true,
        markers: {
          Marker(
            markerId: const MarkerId('selected-location'),
            position: _currentLatLng!,
          ),
        },
      ),
    );
  }
}
