import 'package:flutter/material.dart';
import '../middlewares/admin_auth_middleware.dart';

class AdminAccessButton extends StatefulWidget {
  final bool showAsIcon;
  final EdgeInsets padding;

  const AdminAccessButton({
    this.showAsIcon = false,
    this.padding = const EdgeInsets.all(0),
  });

  @override
  State<AdminAccessButton> createState() => _AdminAccessButtonState();
}

class _AdminAccessButtonState extends State<AdminAccessButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    if (widget.showAsIcon) {
      return MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTap: () => AdminAuthGuard.navigateToAdminPanel(),
          child: Icon(
            Icons.admin_panel_settings,
            color: _isHovered ? Colors.blue[600] : Colors.blue,
            size: 28,
          ),
        ),
      );
    }

    return Padding(
      padding: widget.padding,
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTap: () => AdminAuthGuard.navigateToAdminPanel(),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: _isHovered ? Colors.blue[600] : Colors.blue[500],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.admin_panel_settings, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Text(
                  'Admin Panel',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
