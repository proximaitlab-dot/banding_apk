import 'package:flutter/material.dart';
import '../../../../../core/widgets/app_bottom_nav.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/di/injection_container.dart';
import '../../../../../core/theme/theme_cubit.dart';
import '../../../../auth/domain/repositories/auth_repository.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const AppBottomNav(),
      appBar: AppBar(title: const Text('Settings'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // _buildSectionHeader(context, 'Preferences'),
          // Card(
          //   elevation: 2,
          //   shape: RoundedRectangleBorder(
          //     borderRadius: BorderRadius.circular(12),
          //   ),
          //   child: Column(
          //     children: [
          //       BlocBuilder<ThemeCubit, ThemeMode>(
          //         builder: (context, themeMode) {
          //           final isDark = themeMode == ThemeMode.dark;
          //           return SwitchListTile(
          //             title: const Text('Dark Mode'),
          //             secondary: Icon(
          //               isDark ? Icons.dark_mode : Icons.light_mode,
          //             ),
          //             value: isDark,
          //             onChanged: (value) {
          //               context.read<ThemeCubit>().toggleTheme(value);
          //             },
          //           );
          //         },
          //       ),
          //     ],
          //   ),
          // ),
          const SizedBox(height: 20),
          _buildSectionHeader(context, 'Account'),
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.person),
                  title: const Text('Profile'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    // Navigate to Profile Page
                    // context.push('/profile'); // Assuming route exists or will exist
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.red),
                  title: const Text(
                    'Logout',
                    style: TextStyle(color: Colors.red),
                  ),
                  onTap: () async {
                    await sl<AuthRepository>().logout();
                    if (context.mounted) {
                      context.go('/login');
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
