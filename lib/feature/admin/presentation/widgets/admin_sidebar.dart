import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AdminSidebar extends StatelessWidget {
  final String currentPage;
  final Function(String) onPageChange;

  const AdminSidebar({required this.currentPage, required this.onPageChange});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      color: Color(0xFF1a1a1a),
      child: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                children: [
                  Icon(
                    Icons.admin_panel_settings,
                    color: Colors.blue,
                    size: 32,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Admin Panel',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Divider(color: Colors.grey[700]),
            _SidebarItem(
              icon: Icons.dashboard,
              label: 'Dashboard',
              isActive: currentPage == 'dashboard',
              onTap: () => onPageChange('dashboard'),
            ),
            _SidebarItem(
              icon: Icons.people,
              label: 'User Management',
              isActive: currentPage == 'users',
              onTap: () => onPageChange('users'),
            ),
            Divider(color: Colors.grey[700]),
            _SidebarItem(
              icon: Icons.logout,
              label: 'Logout',
              isActive: false,
              onTap: () {
                Get.back();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SidebarItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  State<_SidebarItem> createState() => _SidebarItemState();
}

class _SidebarItemState extends State<_SidebarItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          color: widget.isActive
              ? Colors.blue[700]
              : (_isHovered ? Colors.grey[800] : null),
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            children: [
              Icon(
                widget.icon,
                color: widget.isActive ? Colors.white : Colors.grey[400],
                size: 20,
              ),
              SizedBox(width: 12),
              Text(
                widget.label,
                style: TextStyle(
                  color: widget.isActive ? Colors.white : Colors.grey[400],
                  fontSize: 14,
                  fontWeight: widget.isActive
                      ? FontWeight.w600
                      : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
