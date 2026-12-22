import 'package:flutter/material.dart';
import 'dart:io';
import 'package:go_router/go_router.dart';
import '../../features/auth/domain/entities/user.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../di/injection_container.dart';

class HeaderWidget extends StatefulWidget implements PreferredSizeWidget {
  const HeaderWidget({super.key, List<Widget>? actions, String? title});

  @override
  State<HeaderWidget> createState() => _HeaderWidgetState();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _HeaderWidgetState extends State<HeaderWidget> {
  User? _currentUser;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUser();
  }

  Future<void> _fetchUser() async {
    final user = await sl<AuthRepository>().getCurrentUser();
    if (mounted) {
      setState(() {
        _currentUser = user;
        _isLoading = false;
      });
    }
  }

  void _handleLogout(BuildContext context) async {
    await sl<AuthRepository>().logout();
    if (context.mounted) {
      context.go('/login');
    }
  }

  void _handleProfile(BuildContext context) {
    if (_currentUser == null) return;

    final role = _currentUser!.role.toLowerCase();
    if (role == 'student') {
      context.go('/student-profile');
    } else if (role == 'teacher') {
      context.go(
        '/teacher-profile',
      ); // Assuming this route exists or will exist
    } else {
      context.go('/staff-profile'); // Assuming this route exists or will exist
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.blue,
      // automaticallyImplyLeading: false, // Don't show back button automatically
      title: Row(
        children: [
          // Left side: Profile Pic
          // if (_currentUser?.instituteProfileUrl != null)
          //   CircleAvatar(
          //     backgroundColor: Colors.grey[200],
          //     backgroundImage:
          //         _currentUser!.instituteProfileUrl!.startsWith('http')
          //         ? NetworkImage(_currentUser!.instituteProfileUrl!)
          //         : FileImage(File(_currentUser!.instituteProfileUrl!))
          //               as ImageProvider,
          //   )
          // else
          //   const CircleAvatar(child: Icon(Icons.school, color: Colors.red)),
          // const SizedBox(width: 12),
          if (!_isLoading && _currentUser != null)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _currentUser!.instituteName ?? _currentUser!.name,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    _currentUser!.role.toUpperCase() + ' ACCOUNT',
                    style: const TextStyle(fontSize: 12, color: Colors.yellow),
                  ),
                ],
              ),
            ),
        ],
      ),
      actions: [
        // Right side: Account icon with dropdown
        PopupMenuButton<String>(
          icon: Icon(Icons.account_circle, size: 36, color: Colors.white),
          onSelected: (value) {
            if (value == 'profile') {
              _handleProfile(context);
            } else if (value == 'logout') {
              _handleLogout(context);
            }
          },
          itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
            const PopupMenuItem<String>(
              value: 'profile',
              child: ListTile(
                leading: Icon(Icons.person),
                title: Text('Profile'),
              ),
            ),
            const PopupMenuDivider(),
            const PopupMenuItem<String>(
              value: 'logout',
              child: ListTile(
                leading: Icon(Icons.logout, color: Colors.red),
                title: Text('Logout', style: TextStyle(color: Colors.red)),
              ),
            ),
          ],
        ),
        const SizedBox(width: 8),
      ],
    );
  }
}
