import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/user_service.dart';
import 'profile_screen.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final _userService = UserService();

  Future<void> _toggleRole(UserModel user) async {
    final newRole = user.role == 'Admin' ? 'User' : 'Admin';
    try {
      await _userService.updateUserRole(user.id, newRole);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Đã đổi vai trò của ${user.fullName} thành $newRole.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_userService.getErrorMessage(e)),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _toggleStatus(UserModel user) async {
    final newStatus = user.status == 'Active' ? 'Blocked' : 'Active';
    try {
      await _userService.updateUserStatus(user.id, newStatus);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newStatus == 'Blocked'
                ? 'Đã khóa tài khoản ${user.fullName}.'
                : 'Đã mở khóa tài khoản ${user.fullName}.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_userService.getErrorMessage(e)),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _confirmDeleteUser(UserModel user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Xác nhận xóa'),
          content: Text('Bạn có chắc muốn xóa hồ sơ của ${user.fullName}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Xóa', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;
    try {
      await _userService.deleteUser(user.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Đã xóa người dùng ${user.fullName}.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_userService.getErrorMessage(e)),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUid = _userService.currentUser?.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý Người dùng (Admin)'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
            icon: const Icon(Icons.account_circle),
            tooltip: 'Hồ sơ cá nhân',
          ),
          IconButton(
            onPressed: () => _userService.signOut(),
            icon: const Icon(Icons.logout),
            tooltip: 'Đăng xuất',
          ),
        ],
      ),
      body: StreamBuilder<List<UserModel>>(
        stream: _userService.getAllUsersStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Lỗi tải danh sách: ${snapshot.error}'));
          }

          final users = snapshot.data ?? [];
          if (users.isEmpty) {
            return const Center(
              child: Text('Danh sách người dùng đang trống.'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              final isSelf = user.id == currentUid;
              final isBlocked = user.status == 'Blocked';
              final isAdmin = user.role == 'Admin';

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor:
                                isBlocked ? Colors.red.shade100 : Colors.blue.shade100,
                            child: Icon(
                              isAdmin ? Icons.admin_panel_settings : Icons.person,
                              color: isBlocked ? Colors.red : Colors.blue,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isSelf ? '${user.fullName} (Bạn)' : user.fullName,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(user.email),
                                Text('SĐT: ${user.phone}'),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          Chip(
                            label: Text(user.role),
                            backgroundColor: isAdmin
                                ? Colors.orange.shade100
                                : Colors.blue.shade100,
                          ),
                          Chip(
                            label: Text(user.status),
                            backgroundColor: isBlocked
                                ? Colors.red.shade100
                                : Colors.green.shade100,
                          ),
                        ],
                      ),
                      if (!isSelf) ...[
                        const Divider(),
                        Wrap(
                          spacing: 8,
                          children: [
                            TextButton.icon(
                              onPressed: () => _toggleRole(user),
                              icon: const Icon(Icons.swap_horiz, size: 18),
                              label: Text(isAdmin ? 'Hạ xuống User' : 'Lên Admin'),
                            ),
                            TextButton.icon(
                              onPressed: () => _toggleStatus(user),
                              icon: Icon(
                                isBlocked ? Icons.lock_open : Icons.block,
                                size: 18,
                                color: isBlocked ? Colors.green : Colors.orange,
                              ),
                              label: Text(
                                isBlocked ? 'Mở khóa' : 'Khóa',
                                style: TextStyle(
                                  color: isBlocked ? Colors.green : Colors.orange,
                                ),
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () => _confirmDeleteUser(user),
                              icon: const Icon(
                                Icons.delete,
                                size: 18,
                                color: Colors.red,
                              ),
                              label: const Text(
                                'Xóa',
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
