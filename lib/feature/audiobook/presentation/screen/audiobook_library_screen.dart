import 'package:book/core/constant/app_color.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/audiobook_model.dart';
import '../../data/pdf_to_audio_service.dart';
import 'pdf_to_audio_converter_screen.dart';

class AudiobookLibraryScreen extends StatefulWidget {
  static const String name = '/audiobook_library';

  const AudiobookLibraryScreen({super.key});

  @override
  State<AudiobookLibraryScreen> createState() => _AudiobookLibraryScreenState();
}

class _AudiobookLibraryScreenState extends State<AudiobookLibraryScreen>
    with SingleTickerProviderStateMixin {
  final PdfToAudioService _service = PdfToAudioService();
  late TabController _tabController;
  List<AudioBook> _myLibrary = [];
  List<AudioBook> _marketplace = [];
  bool _isLoadingMyLibrary = true;
  bool _isLoadingMarketplace = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadAudiobooks();
  }

  void _loadAudiobooks() {
    // Load my library
    _service.fetchUserAudiobooks('current_user_id').then((audiobooks) {
      setState(() {
        _myLibrary = audiobooks;
        _isLoadingMyLibrary = false;
      });
    });

    // Load marketplace
    _service.fetchAllAudiobooks().then((audiobooks) {
      setState(() {
        _marketplace = audiobooks;
        _isLoadingMarketplace = false;
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF2A1B12), Color(0xFF1A120C)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.menu_book,
                          color: AppColors.kAccentColor,
                          size: 32,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Library',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Search bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search audiobooks...',
                    hintStyle: TextStyle(color: Colors.grey[400]),
                    prefixIcon: Icon(Icons.search, color: Colors.grey[400]),
                    filled: true,
                    fillColor: Colors.white38,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Convert PDF to Audio card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 244, 203, 145),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Convert PDF to Audio',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Turn your study notes into immersive audiobooks instantly with AI.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.black87,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: 160,
                        child: ElevatedButton(
                          onPressed: () {
                            Get.to(
                              () => const PdfToAudioConverterScreen(),
                              transition: Transition.rightToLeft,
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.kAccentColor,

                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.cloud_upload_outlined,
                                size: 18,
                                color: Colors.white,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Upload PDF',
                                style: TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Tabs
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                child: TabBar(
                  controller: _tabController,
                  indicatorColor: AppColors.kAccentColor,
                  labelColor: AppColors.kAccentColor,
                  unselectedLabelColor: Colors.grey,
                  tabs: const [
                    Tab(text: 'My Library'),
                    Tab(text: 'Marketplace'),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Tab content
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    // My Library
                    _buildLibraryGrid(_myLibrary, _isLoadingMyLibrary),
                    // Marketplace
                    _buildLibraryGrid(_marketplace, _isLoadingMarketplace),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLibraryGrid(List<AudioBook> audiobooks, bool isLoading) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (audiobooks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.library_music_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No audiobooks yet',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.7,
        crossAxisSpacing: 12,
        mainAxisSpacing: 16,
      ),
      itemCount: audiobooks.length,
      itemBuilder: (context, index) {
        return _buildAudiobookCard(context, audiobooks[index]);
      },
    );
  }

  Widget _buildAudiobookCard(BuildContext context, AudioBook audiobook) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Cover image with play button
        Expanded(
          child: Stack(
            children: [
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.grey[300],
                  image: audiobook.coverImageUrl.isNotEmpty
                      ? DecorationImage(
                          image: NetworkImage(audiobook.coverImageUrl),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: audiobook.coverImageUrl.isEmpty
                    ? Center(
                        child: Icon(
                          Icons.library_music,
                          size: 48,
                          color: Colors.grey[600],
                        ),
                      )
                    : null,
              ),
              // Price badge
              Positioned(
                top: 8,
                left: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD32F2F),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    audiobook.isPremium
                        ? '\$${audiobook.price.toStringAsFixed(2)}'
                        : 'Free',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
              // Play button
              Positioned(
                bottom: 8,
                right: 8,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: IconButton(
                    onPressed: () {
                      _service.incrementAudiobookViews(audiobook.id);
                    },
                    icon: const Icon(
                      Icons.play_arrow,
                      color: Color(0xFFD32F2F),
                      size: 24,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Title
        Text(
          audiobook.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 4),
        // Narrator and duration
        Text(
          'Narrated by ${audiobook.narratorVoice}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
        const SizedBox(height: 2),
        Text(
          audiobook.durationDisplay,
          style: TextStyle(fontSize: 11, color: Colors.grey[500]),
        ),
      ],
    );
  }
}
