import 'package:book/core/constant/app_color.dart';
import 'package:book/feature/sell/data/improved_book_extractor.dart';
import 'package:flutter/material.dart';

class BookAnalysisResultDialog extends StatelessWidget {
  final BookInfo? bookInfo;
  final VoidCallback onConfirm;

  const BookAnalysisResultDialog({
    Key? key,
    required this.bookInfo,
    required this.onConfirm,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('📚 Detected Book Information'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (bookInfo != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Title:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  bookInfo!.title.isNotEmpty ? bookInfo!.title : 'Not detected',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Author:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  bookInfo!.author.isNotEmpty
                      ? bookInfo!.author
                      : 'Not detected',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            )
          else
            const Text('No book information detected'),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.kAccentColor,
          ),
          onPressed: () {
            Navigator.pop(context);
            onConfirm();
          },
          child: const Text(
            'Use This Info',
            style: TextStyle(color: Colors.white),
          ),
        ),
      ],
    );
  }
}
