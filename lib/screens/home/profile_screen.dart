import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_book/models/user.dart';
import 'package:flutter_book/providers/auth_provider.dart';
import 'package:flutter_book/screens/auth/login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        final currentUser = authProvider.currentUser;

        if (currentUser == null) {
          return const Scaffold(
            body: Center(child: Text('Chưa đăng nhập')),
          );
        }

        return Scaffold(
      appBar: AppBar(
        title: const Text('Cá nhân'),
      ),
      body: ListView(
        children: [
          // User Info Card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Theme.of(context).primaryColor,
                  Theme.of(context).primaryColor.withValues(alpha: 0.8),
                ],
              ),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.person,
                    size: 60,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  currentUser.fullName,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  currentUser.email,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                ),
                const SizedBox(height: 8),
                Chip(
                  label: Text(
                    _getRoleText(currentUser.role),
                    style: const TextStyle(color: Colors.white),
                  ),
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
                ),
              ],
            ),
          ),

          // Menu Items
          const SizedBox(height: 16),
          _buildMenuItem(
            context,
            icon: Icons.person_outline,
            title: 'Thông tin cá nhân',
            onTap: () {
              // TODO: Navigate to profile edit screen
            },
          ),
          _buildMenuItem(
            context,
            icon: Icons.notifications_outlined,
            title: 'Thông báo',
            onTap: () {
              // TODO: Navigate to notifications screen
            },
          ),
          _buildMenuItem(
            context,
            icon: Icons.history,
            title: 'Lịch sử mượn sách',
            onTap: () {
              // TODO: Navigate to loan history
            },
          ),
          if (currentUser.role == 'librarian' ||
              currentUser.role == 'admin') ...[
            const Divider(height: 32, thickness: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                'QUẢN TRỊ',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: Colors.grey[600],
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
            _buildMenuItem(
              context,
              icon: Icons.library_books,
              title: 'Quản lý sách',
              onTap: () {
                // TODO: Navigate to book management
              },
            ),
            _buildMenuItem(
              context,
              icon: Icons.people_outline,
              title: 'Quản lý người dùng',
              onTap: () {
                // TODO: Navigate to user management
              },
            ),
            _buildMenuItem(
              context,
              icon: Icons.bar_chart,
              title: 'Thống kê',
              onTap: () {
                // TODO: Navigate to statistics screen
              },
            ),
          ],
          const Divider(height: 32, thickness: 8),
          _buildMenuItem(
            context,
            icon: Icons.settings_outlined,
            title: 'Cài đặt',
            onTap: () {
              // TODO: Navigate to settings
            },
          ),
          _buildMenuItem(
            context,
            icon: Icons.help_outline,
            title: 'Trợ giúp',
            onTap: () {
              // TODO: Navigate to help screen
            },
          ),
          _buildMenuItem(
            context,
            icon: Icons.logout,
            title: 'Đăng xuất',
            textColor: Colors.red,
            onTap: () {
              _showLogoutDialog(context, authProvider);
            },
          ),
        ],
      ),
    );
      },
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? textColor,
  }) {
    return ListTile(
      leading: Icon(icon, color: textColor),
      title: Text(
        title,
        style: TextStyle(color: textColor),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  String _getRoleText(String role) {
    switch (role) {
      case 'user':
        return 'Người dùng';
      case 'librarian':
        return 'Thủ thư';
      case 'admin':
        return 'Quản trị viên';
      default:
        return 'Người dùng';
    }
  }

  void _showLogoutDialog(BuildContext context, AuthProvider authProvider) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Đăng xuất'),
        content: const Text('Bạn có chắc chắn muốn đăng xuất?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await authProvider.logout();

              if (!context.mounted) return;

              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
  }
}
