import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../constants/student_route_list.dart';
import '../di/injection_container.dart';
import '../branding/app_branding.dart';
import '../i18n/app_lang.dart';
import '../theme/colors.dart';
import 'server_logo.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';

class AppDrawer extends StatelessWidget {
  /// ঐচ্ছিক — দিলে এই আইটেমগুলোই দেখাবে; না দিলে ডিফল্ট স্টুডেন্ট মেনু।
  final List<Widget>? menuItems;

  const AppDrawer({super.key, this.menuItems});

  @override
  Widget build(BuildContext context) {
    if (menuItems != null) {
      return Drawer(
        backgroundColor: AppColors.background,
        child: ListView(padding: EdgeInsets.zero, children: menuItems!),
      );
    }

    return Drawer(
      backgroundColor: AppColors.background,
      child: Column(
          children: [
            _header(context),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  _item(context, Icons.dashboard_rounded, tr('dashboard'),
                      AppColors.primary, () => context.go(StudentRouteList.dashboard.route)),
                  _item(context, Icons.person_rounded, tr('profile'),
                      AppColors.teal, () => context.go('/student-profile')),
                  _item(context, Icons.videocam_rounded, tr('live_class'),
                      AppColors.danger, () => context.go(StudentRouteList.live_class.route)),
                  _item(context, Icons.play_circle_fill_rounded, tr('recorded_class'),
                      AppColors.purple, () => context.go(StudentRouteList.record_class.route)),
                  _item(context, Icons.folder_rounded, tr('class_content'),
                      AppColors.primary, () => context.go(StudentRouteList.class_content.route)),
                  _item(context, Icons.calendar_month_rounded, tr('routine'),
                      AppColors.purple, () => context.go(StudentRouteList.class_schedule.route)),
                  _item(context, Icons.access_time_filled_rounded, tr('attendance'),
                      AppColors.green, () => context.go(StudentRouteList.attendance_history.route)),
                  _item(context, Icons.assignment_turned_in_rounded, tr('result'),
                      AppColors.purple, () => context.go(StudentRouteList.result_history.route)),
                  _item(context, Icons.badge_rounded, tr('admit_card'),
                      AppColors.teal, () => context.go(StudentRouteList.admit_card.route)),
                  _item(context, Icons.menu_book_rounded, tr('homework'),
                      AppColors.pink, () => context.go(StudentRouteList.homework_history.route)),
                  _item(context, Icons.fact_check_rounded, tr('task_report'),
                      AppColors.primaryDeep, () => context.go(StudentRouteList.class_task_report.route)),
                  _item(context, Icons.monetization_on_rounded, tr('payment'),
                      AppColors.orange, () => context.go(StudentRouteList.payment_history.route)),
                  _item(context, Icons.settings_rounded, tr('settings'),
                      AppColors.muted, () => context.go(StudentRouteList.settings.route)),
                  const Divider(height: 20, indent: 16, endIndent: 16),
                  _item(context, Icons.logout_rounded, tr('logout'),
                      AppColors.danger, () => _logout(context), danger: true),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                  '${AppBranding.name} • ${AppBranding.poweredBy}',
                  style: TextStyle(fontSize: 11, color: AppColors.muted),
                ),
              ),
            ),
          ],
        ),
    );
  }

  Widget _header(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        20,
        24 + MediaQuery.of(context).padding.top,
        20,
        24,
      ),
      decoration: const BoxDecoration(gradient: AppColors.heroGradient),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const ServerLogo(size: 56),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppBranding.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  tr('student_portal'),
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.85),
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _item(
    BuildContext context,
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap, {
    bool danger = false,
  }) {
    return ListTile(
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(11),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(
        label,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: danger ? AppColors.danger : AppColors.ink,
        ),
      ),
      onTap: () {
        Navigator.of(context).pop(); // drawer বন্ধ
        onTap();
      },
    );
  }

  Future<void> _logout(BuildContext context) async {
    try {
      await sl<AuthRepository>().logout();
    } catch (_) {}
    if (context.mounted) context.go('/login');
  }
}
