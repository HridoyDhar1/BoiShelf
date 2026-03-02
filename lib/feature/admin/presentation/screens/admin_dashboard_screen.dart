import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/admin_dashboard_controller.dart';
import '../widgets/admin_sidebar.dart';
import '../../data/models/admin_pdf.dart';
import '../../data/models/admin_user.dart';

class AdminDashboardScreen extends StatefulWidget {
  static const String name = '/admin-dashboard';

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final AdminDashboardController controller = Get.put(
    AdminDashboardController(),
  );
  String currentPage = 'dashboard';
  AdminUser? selectedUserForProfile;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          AdminSidebar(
            currentPage: currentPage,
            onPageChange: (page) {
              setState(() {
                currentPage = page;
                selectedUserForProfile = null;
              });
            },
          ),
          Expanded(
            child: Container(
              color: Colors.grey[50],
              child: SingleChildScrollView(child: _buildCurrentPage()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentPage() {
    if (selectedUserForProfile != null) {
      return _buildUserProfile();
    }

    switch (currentPage) {
      case 'dashboard':
        return _buildDashboard();
      case 'users':
        return _buildUserManagement();
      default:
        return _buildDashboard();
    }
  }

  Widget _buildDashboard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Removed Header with Search
        SizedBox(height: 20),
        Padding(
          padding: EdgeInsets.all(30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Dashboard Title
              Text(
                'Dashboard',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              Text(
                'Overview of your platform activity',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
              SizedBox(height: 30),

              // Stats Cards Row
              Obx(() {
                if (controller.isLoading.value) {
                  return Center(child: CircularProgressIndicator());
                }
                var stats = controller.dashboardStats.value;
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _CompactStatCard(
                        title: 'Total Users',
                        value: stats.totalUsers.toString(),
                        change: '+12%',
                        icon: Icons.people,
                        color: Colors.blue,
                      ),
                      SizedBox(width: 20),
                      _CompactStatCard(
                        title: 'Total Books',
                        value: stats.totalBooks.toString(),
                        change: '+8%',
                        icon: Icons.book,
                        color: Colors.amber,
                      ),
                      SizedBox(width: 20),
                      _CompactStatCard(
                        title: 'Premium Users',
                        value: stats.premiumUsers.toString(),
                        change: '+5%',
                        icon: Icons.star,
                        color: Colors.orange,
                      ),
                    ],
                  ),
                );
              }),
              SizedBox(height: 40),

              // Recently Bought Books
              Container(
                padding: EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Recently Bought Books',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'VIEW ALL →',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        columns: [
                          DataColumn(label: Text('BOOK TITLE')),
                          DataColumn(label: Text('BUYER')),
                          DataColumn(label: Text('PRICE')),
                          DataColumn(label: Text('DATE')),
                          DataColumn(label: Text('STATUS')),
                        ],
                        rows: [
                          DataRow(
                            cells: [
                              DataCell(Text('To Kill a Mockingbird')),
                              DataCell(Text('Jane Doe')),
                              DataCell(Text('\$12.99')),
                              DataCell(Text('Today')),
                              DataCell(
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.green[100],
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    'COMPLETED',
                                    style: TextStyle(
                                      color: Colors.green[700],
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          DataRow(
                            cells: [
                              DataCell(Text('The Great Gatsby')),
                              DataCell(Text('John Smith')),
                              DataCell(Text('\$15.99')),
                              DataCell(Text('Yesterday')),
                              DataCell(
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.green[100],
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    'COMPLETED',
                                    style: TextStyle(
                                      color: Colors.green[700],
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          DataRow(
                            cells: [
                              DataCell(Text('1984')),
                              DataCell(Text('Sarah K.')),
                              DataCell(Text('\$10.99')),
                              DataCell(Text('2 days ago')),
                              DataCell(
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.green[100],
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    'COMPLETED',
                                    style: TextStyle(
                                      color: Colors.green[700],
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildUserProfile() {
    return _UserProfilePage(
      user: selectedUserForProfile!,
      controller: controller,
      onBack: () {
        setState(() => selectedUserForProfile = null);
      },
    );
  }

  Widget _buildUserManagement() {
    return _UserManagementPage(
      controller: controller,
      onUserSelected: (user) {
        setState(() => selectedUserForProfile = user);
      },
    );
  }
}

// Metric Card
class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final String change;

  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.change,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[600],
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
              Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
            ],
          ),
          Text(
            '$change',
            style: TextStyle(
              fontSize: 12,
              color: change.startsWith('-') ? Colors.red : Colors.green,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// Stat Item Widget

class _QuickActionButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;

  const _QuickActionButton({required this.label, required this.onTap});

  @override
  State<_QuickActionButton> createState() => _QuickActionButtonState();
}

class _QuickActionButtonState extends State<_QuickActionButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: _isHovered ? Colors.blue[600] : Colors.blue[500],
            borderRadius: BorderRadius.circular(6),
          ),
          child: Center(
            child: Text(
              widget.label,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// User Profile Page - Full Page View
class _UserProfilePage extends StatelessWidget {
  final AdminUser user;
  final AdminDashboardController controller;
  final VoidCallback onBack;

  const _UserProfilePage({
    required this.user,
    required this.controller,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(30),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Back Button
            GestureDetector(
              onTap: onBack,
              child: Row(
                children: [
                  Icon(Icons.arrow_back, color: Colors.blue),
                  SizedBox(width: 8),
                  Text(
                    'Back to Users',
                    style: TextStyle(
                      color: Colors.blue,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 30),

            // Profile Header
            Container(
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[200]!),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.blue[100],
                    child: Text(
                      user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ),
                  SizedBox(width: 30),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          user.email,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                        SizedBox(height: 12),
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: user.plan == 'Premium'
                                    ? Colors.amber[100]
                                    : Colors.grey[100],
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                user.plan.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: user.plan == 'Premium'
                                      ? Colors.amber[700]
                                      : Colors.grey[700],
                                ),
                              ),
                            ),
                            SizedBox(width: 8),
                            if (user.isBanned)
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.red[100],
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  'BANNED',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.red[700],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 30),

            // Statistics Grid
            Text(
              'Activity Statistics',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 4,
              childAspectRatio: 1.4,
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              children: [
                _ProfileStatCard(
                  label: 'Books Uploaded',
                  value: user.totalBooks.toString(),
                  icon: Icons.book,
                  color: Colors.blue,
                ),
                _ProfileStatCard(
                  label: 'Books Sold',
                  value: user.totalBooksSold.toString(),
                  icon: Icons.shopping_cart,
                  color: Colors.green,
                ),
                _ProfileStatCard(
                  label: 'Books Bought',
                  value: user.totalBooksBought.toString(),
                  icon: Icons.library_books,
                  color: Colors.purple,
                ),
                _ProfileStatCard(
                  label: 'PDFs Uploaded',
                  value: user.totalPdfsUploaded.toString(),
                  icon: Icons.picture_as_pdf,
                  color: Colors.orange,
                ),
                _ProfileStatCard(
                  label: 'Audio Converted',
                  value: user.totalAudioConverted.toString(),
                  icon: Icons.volume_up,
                  color: Colors.red,
                ),
                _ProfileStatCard(
                  label: 'AI Requests',
                  value: user.aiUsageCount.toString(),
                  icon: Icons.psychology,
                  color: Colors.indigo,
                ),
                _ProfileStatCard(
                  label: 'Total Spent',
                  value: '\$${user.estimatedCost.toStringAsFixed(2)}',
                  icon: Icons.attach_money,
                  color: Colors.teal,
                ),
                _ProfileStatCard(
                  label: 'Account Age',
                  value:
                      '${DateTime.now().difference(user.createdAt).inDays} days',
                  icon: Icons.calendar_today,
                  color: Colors.cyan,
                ),
              ],
            ),
            SizedBox(height: 30),

            // Additional Info
            Container(
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Account Information',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 16),
                  _InfoRow(
                    label: 'Joined',
                    value: user.createdAt.toString().split(' ')[0],
                  ),
                  _InfoRow(
                    label: 'Last Active',
                    value: user.lastActive?.toString().split(' ')[0] ?? 'Never',
                  ),
                  _InfoRow(
                    label: 'Status',
                    value: user.isBanned ? 'BANNED' : 'ACTIVE',
                  ),
                ],
              ),
            ),
            SizedBox(height: 30),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      controller.banUser(user.id);
                      onBack();
                    },
                    icon: Icon(
                      user.isBanned ? Icons.check_circle : Icons.block,
                    ),
                    label: Text(user.isBanned ? 'Unban User' : 'Ban User'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: user.isBanned
                          ? Colors.green
                          : Colors.red,
                      padding: EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      controller.upgradeToPremium(user.id);
                      onBack();
                    },
                    icon: Icon(Icons.star),
                    label: Text('Upgrade to Premium'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onBack,
                    icon: Icon(Icons.close),
                    label: Text('Close'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[400],
                      padding: EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

class _ProfileStatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _ProfileStatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 24),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 14)),
          Text(
            value,
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

// User Management Page
class _UserManagementPage extends StatefulWidget {
  final AdminDashboardController controller;
  final Function(AdminUser) onUserSelected;

  const _UserManagementPage({
    required this.controller,
    required this.onUserSelected,
  });

  @override
  State<_UserManagementPage> createState() => _UserManagementPageState();
}

class _UserManagementPageState extends State<_UserManagementPage> {
  late TextEditingController searchController;
  Set<String> selectedUsers = {};

  @override
  void initState() {
    super.initState();
    searchController = TextEditingController();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'User Management',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: () => _exportCSV(),
                    icon: Icon(Icons.download),
                    label: Text('Export CSV'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.blue,
                      side: BorderSide(color: Colors.blue),
                    ),
                  ),
                  SizedBox(width: 12),
                  if (selectedUsers.isNotEmpty)
                    ElevatedButton.icon(
                      onPressed: () => _sendMessage(),
                      icon: Icon(Icons.message),
                      label: Text('Message Selected'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                      ),
                    ),
                ],
              ),
            ],
          ),
          SizedBox(height: 20),
          // Search Bar
          Container(
            padding: EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: TextField(
              controller: searchController,
              onChanged: widget.controller.searchUsers,
              decoration: InputDecoration(
                hintText: 'Search by name or email...',
                border: InputBorder.none,
                prefixIcon: Icon(Icons.search, color: Colors.grey),
              ),
            ),
          ),
          SizedBox(height: 30),
          // Stat Cards
          Obx(() {
            var users = widget.controller.users;
            int topBuyers = users.where((u) => u.estimatedCost > 100).length;
            int recentlyActive = users.where((u) {
              var last = u.lastActive;
              if (last == null) return false;
              return last.isAfter(DateTime.now().subtract(Duration(days: 7)));
            }).length;
            int newRegistrations = users.where((u) {
              return u.createdAt.isAfter(
                DateTime.now().subtract(Duration(days: 7)),
              );
            }).length;
            int churnRisk = users.where((u) {
              var last = u.lastActive;
              if (last == null) return true;
              return last.isBefore(DateTime.now().subtract(Duration(days: 30)));
            }).length;

            return GridView.count(
              crossAxisCount: 4,
              childAspectRatio: 1.8,
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,
              shrinkWrap: true,
              children: [
                _MetricCard(
                  label: 'TOP BUYERS',
                  value: topBuyers.toString(),
                  icon: Icons.shopping_cart,
                  color: Colors.blue,
                  change: '-12%',
                ),
                _MetricCard(
                  label: 'RECENTLY ACTIVE',
                  value: recentlyActive.toString(),
                  icon: Icons.flash_on,
                  color: Colors.amber,
                  change: '-8%',
                ),
                _MetricCard(
                  label: 'NEW REGISTRATIONS',
                  value: newRegistrations.toString(),
                  icon: Icons.arrow_upward,
                  color: Colors.green,
                  change: '+5%',
                ),
                _MetricCard(
                  label: 'CHURN RISK',
                  value: churnRisk.toString(),
                  icon: Icons.warning,
                  color: Colors.red,
                  change: '-3%',
                ),
              ],
            );
          }),
          SizedBox(height: 30),
          // Users Table
          Obx(() {
            var users = widget.controller.searchQuery.isEmpty
                ? widget.controller.users
                : widget.controller.searchResults;

            if (users.isEmpty) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.all(50),
                  child: Text('No users found'),
                ),
              );
            }

            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: [
                    DataColumn(
                      label: Checkbox(
                        value:
                            selectedUsers.length == users.length &&
                            users.isNotEmpty,
                        onChanged: (checked) {
                          setState(() {
                            if (checked == true) {
                              selectedUsers = users.map((u) => u.id).toSet();
                            } else {
                              selectedUsers.clear();
                            }
                          });
                        },
                      ),
                    ),
                    DataColumn(label: Text('NAME')),
                    DataColumn(label: Text('EMAIL')),
                    DataColumn(label: Text('JOIN DATE')),
                    DataColumn(label: Text('PDFs UPLOADED')),
                    DataColumn(label: Text('AUDIO CONVERTED')),
                    DataColumn(label: Text('STATUS')),
                  ],
                  rows: users
                      .map(
                        (user) => DataRow(
                          onSelectChanged: (_) => _showUserDetails(user),
                          cells: [
                            DataCell(
                              Checkbox(
                                value: selectedUsers.contains(user.id),
                                onChanged: (checked) {
                                  setState(() {
                                    if (checked == true) {
                                      selectedUsers.add(user.id);
                                    } else {
                                      selectedUsers.remove(user.id);
                                    }
                                  });
                                },
                              ),
                            ),
                            DataCell(
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 16,
                                    child: Text(
                                      user.name.isNotEmpty ? user.name[0] : '?',
                                    ),
                                  ),
                                  SizedBox(width: 10),
                                  Text(user.name),
                                ],
                              ),
                            ),
                            DataCell(Text(user.email)),
                            DataCell(
                              Text(user.createdAt.toString().split(' ')[0]),
                            ),
                            DataCell(
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.blue[50],
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${user.totalPdfsUploaded}',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                            DataCell(
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.green[50],
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${user.totalAudioConverted}',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                            DataCell(
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: user.isBanned
                                      ? Colors.red[100]
                                      : user.plan == 'Premium'
                                      ? Colors.amber[100]
                                      : Colors.green[100],
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  user.isBanned
                                      ? 'BANNED'
                                      : user.plan.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: user.isBanned
                                        ? Colors.red
                                        : user.plan == 'Premium'
                                        ? Colors.amber[700]
                                        : Colors.green[700],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                      .toList(),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  void _showUserDetails(AdminUser user) {
    widget.onUserSelected(user);
  }

  void _exportCSV() {
    Get.snackbar('Export', 'Exporting user data...');
  }

  void _sendMessage() {
    Get.snackbar(
      'Message',
      'Sending message to ${selectedUsers.length} users...',
    );
  }
}

// PDF Management Page
class _PDFManagementPage extends StatefulWidget {
  final AdminDashboardController controller;

  const _PDFManagementPage({required this.controller});

  @override
  State<_PDFManagementPage> createState() => _PDFManagementPageState();
}

class _PDFManagementPageState extends State<_PDFManagementPage> {
  String selectedStatus = 'all';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PDF Management',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          SizedBox(height: 20),
          Row(
            children: [
              _FilterButton(
                label: 'All',
                isActive: selectedStatus == 'all',
                onTap: () => setState(() {
                  selectedStatus = 'all';
                  widget.controller.loadPDFs();
                }),
              ),
              SizedBox(width: 10),
              _FilterButton(
                label: 'Pending',
                isActive: selectedStatus == 'pending',
                onTap: () => setState(() {
                  selectedStatus = 'pending';
                  widget.controller.getPDFsByStatus(ProcessingStatus.pending);
                }),
              ),
              SizedBox(width: 10),
              _FilterButton(
                label: 'Processing',
                isActive: selectedStatus == 'processing',
                onTap: () => setState(() {
                  selectedStatus = 'processing';
                  widget.controller.getPDFsByStatus(
                    ProcessingStatus.processing,
                  );
                }),
              ),
              SizedBox(width: 10),
              _FilterButton(
                label: 'Completed',
                isActive: selectedStatus == 'completed',
                onTap: () => setState(() {
                  selectedStatus = 'completed';
                  widget.controller.getPDFsByStatus(ProcessingStatus.completed);
                }),
              ),
              SizedBox(width: 10),
              _FilterButton(
                label: 'Failed',
                isActive: selectedStatus == 'failed',
                onTap: () => setState(() {
                  selectedStatus = 'failed';
                  widget.controller.getPDFsByStatus(ProcessingStatus.failed);
                }),
              ),
            ],
          ),
          SizedBox(height: 30),
          Obx(() {
            if (widget.controller.pdfs.isEmpty) {
              return Center(child: Text('No PDFs found'));
            }

            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: [
                    DataColumn(label: Text('File Name')),
                    DataColumn(label: Text('Uploaded By')),
                    DataColumn(label: Text('Pages')),
                    DataColumn(label: Text('Size (MB)')),
                    DataColumn(label: Text('Status')),
                    DataColumn(label: Text('Uploaded At')),
                    DataColumn(label: Text('Actions')),
                  ],
                  rows: widget.controller.pdfs
                      .map(
                        (pdf) => DataRow(
                          cells: [
                            DataCell(
                              Text(
                                pdf.fileName.length > 30
                                    ? '${pdf.fileName.substring(0, 30)}...'
                                    : pdf.fileName,
                              ),
                            ),
                            DataCell(Text(pdf.uploaderEmail)),
                            DataCell(Text(pdf.pageCount.toString())),
                            DataCell(Text(pdf.fileSizeInMB.toStringAsFixed(2))),
                            DataCell(_PDFStatusWidget(pdf.status)),
                            DataCell(
                              Text(
                                '${pdf.uploadedAt.month}/${pdf.uploadedAt.day}/${pdf.uploadedAt.year}',
                              ),
                            ),
                            DataCell(
                              Row(
                                children: [
                                  _ActionButton(
                                    label: 'Delete',
                                    onTap: () =>
                                        widget.controller.deletePDF(pdf.id),
                                    color: Colors.red,
                                  ),
                                  SizedBox(width: 8),
                                  _ActionButton(
                                    label: 'Flag',
                                    onTap: () =>
                                        _showFlagDialog(context, pdf.id),
                                    color: Colors.orange,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )
                      .toList(),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  void _showFlagDialog(BuildContext context, String pdfId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Flag PDF for Moderation'),
        content: TextField(
          decoration: InputDecoration(hintText: 'Reason for flagging...'),
          onChanged: (value) {},
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
            },
            child: Text('Flag'),
          ),
        ],
      ),
    );
  }
}

class _PDFStatusWidget extends StatelessWidget {
  final ProcessingStatus status;

  const _PDFStatusWidget(this.status);

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    String label;
    IconData icon;

    switch (status) {
      case ProcessingStatus.pending:
        bgColor = Colors.orange[100]!;
        label = 'Pending';
        icon = Icons.hourglass_empty;
        break;
      case ProcessingStatus.processing:
        bgColor = Colors.blue[100]!;
        label = 'Processing';
        icon = Icons.hourglass_bottom;
        break;
      case ProcessingStatus.completed:
        bgColor = Colors.green[100]!;
        label = 'Completed';
        icon = Icons.check_circle;
        break;
      case ProcessingStatus.failed:
        bgColor = Colors.red[100]!;
        label = 'Failed';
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
          Icon(icon, size: 14),
          SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

// Cost Monitoring Page (removed - unused)

// Content Moderation Page
class _ContentModerationPage extends StatefulWidget {
  final AdminDashboardController controller;

  const _ContentModerationPage({required this.controller});

  @override
  State<_ContentModerationPage> createState() => _ContentModerationPageState();
}

class _ContentModerationPageState extends State<_ContentModerationPage> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Content Moderation',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          SizedBox(height: 30),
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Moderation Guidelines',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 20),
                _GuidelineItem(
                  title: 'Copyrighted Content',
                  description:
                      'Remove PDFs with copyrighted material or licensing issues',
                ),
                _GuidelineItem(
                  title: 'Inappropriate Material',
                  description:
                      'Flag content that violates community standards or contains explicit material',
                ),
                _GuidelineItem(
                  title: 'Large Files',
                  description:
                      'Monitor unusually large file uploads that may be spam or abused',
                ),
                _GuidelineItem(
                  title: 'Suspicious Patterns',
                  description:
                      'Track users uploading excessive amounts in short periods',
                ),
              ],
            ),
          ),
          SizedBox(height: 30),
          Text(
            'Flagged PDFs',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 15),
          Obx(() {
            var flaggedPDFs = widget.controller.pdfs
                .where(
                  (pdf) => pdf.flagReason != null && pdf.flagReason!.isNotEmpty,
                )
                .toList();

            if (flaggedPDFs.isEmpty) {
              return Container(
                padding: EdgeInsets.all(40),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: Center(child: Text('No flagged PDFs')),
              );
            }

            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: [
                    DataColumn(label: Text('File Name')),
                    DataColumn(label: Text('Flag Reason')),
                    DataColumn(label: Text('Actions')),
                  ],
                  rows: flaggedPDFs
                      .map(
                        (pdf) => DataRow(
                          cells: [
                            DataCell(Text(pdf.fileName)),
                            DataCell(Text(pdf.flagReason ?? '')),
                            DataCell(
                              _ActionButton(
                                label: 'Delete',
                                onTap: () =>
                                    widget.controller.deletePDF(pdf.id),
                                color: Colors.red,
                              ),
                            ),
                          ],
                        ),
                      )
                      .toList(),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _GuidelineItem extends StatelessWidget {
  final String title;
  final String description;

  const _GuidelineItem({required this.title, required this.description});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          SizedBox(height: 4),
          Text(
            description,
            style: TextStyle(color: Colors.grey[600], fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  final Color color;

  const _ActionButton({
    required this.label,
    required this.onTap,
    required this.color,
  });

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: widget.color.withOpacity(_isHovered ? 0.9 : 0.8),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            widget.label,
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterButton extends StatefulWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _FilterButton({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  State<_FilterButton> createState() => _FilterButtonState();
}

class _FilterButtonState extends State<_FilterButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: widget.isActive ? Colors.blue[500] : Colors.grey[100],
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: widget.isActive ? Colors.blue[500]! : Colors.grey[300]!,
            ),
          ),
          child: Text(
            widget.label,
            style: TextStyle(
              color: widget.isActive ? Colors.white : Colors.grey[700],
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

// Compact Stat Card Widget
class _CompactStatCard extends StatelessWidget {
  final String title;
  final String value;
  final String change;
  final IconData icon;
  final Color color;

  const _CompactStatCard({
    required this.title,
    required this.value,
    required this.change,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    bool isPositive = change.startsWith('+');

    return Container(
      width: 180,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[600],
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
            ],
          ),
          Row(
            children: [
              Icon(
                isPositive ? Icons.arrow_upward : Icons.arrow_downward,
                color: isPositive ? Colors.green : Colors.red,
                size: 12,
              ),
              SizedBox(width: 4),
              Text(
                change,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isPositive ? Colors.green : Colors.red,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
