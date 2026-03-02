import 'package:flutter/material.dart';
import '../../data/models/admin_pdf.dart';

class PDFStatusBadge extends StatelessWidget {
  final ProcessingStatus status;

  const PDFStatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color textColor;
    IconData icon;

    switch (status) {
      case ProcessingStatus.pending:
        bgColor = Colors.orange[100]!;
        textColor = Colors.orange[700]!;
        icon = Icons.hourglass_empty;
        break;
      case ProcessingStatus.processing:
        bgColor = Colors.blue[100]!;
        textColor = Colors.blue[700]!;
        icon = Icons.hourglass_bottom;
        break;
      case ProcessingStatus.completed:
        bgColor = Colors.green[100]!;
        textColor = Colors.green[700]!;
        icon = Icons.check_circle;
        break;
      case ProcessingStatus.failed:
        bgColor = Colors.red[100]!;
        textColor = Colors.red[700]!;
        icon = Icons.error;
        break;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: textColor, size: 14),
          SizedBox(width: 4),
          Text(
            status.name.toUpperCase(),
            style: TextStyle(
              color: textColor,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
