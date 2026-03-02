import 'dart:async';
import 'package:flutter/material.dart';

class BookCarousel extends StatefulWidget {
  final List books;

  const BookCarousel({super.key, required this.books});

  @override
  State<BookCarousel> createState() => _BookCarouselState();
}

class _BookCarouselState extends State<BookCarousel> {
  final PageController _controller = PageController();
  Timer? _timer;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _startAutoSlide();
  }

  void _startAutoSlide() {
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!_controller.hasClients || widget.books.isEmpty) return;

      final nextIndex = (_currentIndex + 1) % widget.books.length;

      _controller.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.books.isEmpty) {
      return const SizedBox(height: 380);
    }

    /// 🔹 CURRENT BOOK TITLE (FIXED & DYNAMIC)
    final currentBook = widget.books[_currentIndex] as Map<String, dynamic>;
    final String currentTitle = currentBook['book_name'] ?? 'Unknown Book';

    return SizedBox(
      height: 380,
      width: double.infinity,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            /// 🔹 IMAGE SLIDER (ONLY THIS MOVES)
            PageView.builder(
              controller: _controller,
              itemCount: widget.books.length,
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              itemBuilder: (context, index) {
                final book = widget.books[index] as Map<String, dynamic>;
                final List images = book['image_urls'] ?? [];

                return images.isNotEmpty
                    ? Image.network(
                        images[0],
                        fit: BoxFit.contain,
                        width: double.infinity,
                      )
                    : Container(color: Colors.grey[300]);
              },
            ),

            /// 🔹 DARK GRADIENT OVERLAY
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.25),
                      Colors.black.withOpacity(0.65),
                    ],
                  ),
                ),
              ),
            ),

            /// 🔹 FIXED SEARCH BAR
            // Positioned(
            //   top: 16,
            //   left: 16,
            //   right: 16,
            //   child: Container(
            //     height: 48,
            //     decoration: BoxDecoration(
            //       color: Colors.white.withOpacity(0.6),
            //       borderRadius: BorderRadius.circular(30),
            //       boxShadow: [
            //         BoxShadow(
            //           color: Colors.black.withOpacity(0.2),
            //           blurRadius: 10,
            //           offset: const Offset(0, 4),
            //         ),
            //       ],
            //     ),
            //     child: const TextField(
            //       decoration: InputDecoration(
            //         hintText: 'Search books',
            //         prefixIcon: Icon(Icons.search),
            //         border: InputBorder.none,
            //         contentPadding: EdgeInsets.symmetric(vertical: 14),
            //       ),
            //     ),
            //   ),
            // ),

            /// 🔹 FIXED DYNAMIC TITLE
            Positioned(
              left: 20,
              right: 80,
              bottom: 40,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.2),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: Text(
                  currentTitle.toUpperCase(),
                  key: ValueKey(currentTitle),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    height: 1.3,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),

            /// 🔹 BOTTOM LEFT INDICATORS (FIXED)
            Positioned(
              left: 16,
              bottom: 16,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  widget.books.length,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    width: _currentIndex == i ? 26 : 10,
                    height: 6,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color: _currentIndex == i
                          ? const Color(0xffec6d13)
                          : Colors.white.withOpacity(0.5),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
