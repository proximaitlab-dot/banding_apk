import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../constants/student_route_list.dart';
import '../di/injection_container.dart';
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
                  _item(context, Icons.dashboard_rounded, 'ড্যাশবোর্ড',
                      AppColors.primary, () => context.go(StudentRouteList.dashboard.route)),
                  _item(context, Icons.person_rounded, 'প্রোফাইল',
                      AppColors.teal, () => context.go('/student-profile')),
                  _item(context, Icons.videocam_rounded, 'লাইভ ক্লাস',
                      AppColors.danger, () => context.go(StudentRouteList.live_class.route)),
                  _item(context, Icons.play_circle_fill_rounded, 'রেকর্ডেড ক্লাস',
                      AppColors.purple, () => context.go(StudentRouteList.record_class.route)),
                  _item(context, Icons.folder_rounded, 'ক্লাস কনটেন্ট',
                      AppColors.primary, () => context.go(StudentRouteList.class_content.route)),
                  _item(context, Icons.assignment_rounded, 'আমার পরীক্ষা',
                      AppColors.orange, () => context.go(StudentRouteList.my_exams.route)),
                  _item(context, Icons.calendar_month_rounded, 'রুটিন',
                      AppColors.purple, () => context.go(StudentRouteList.class_schedule.route)),
                  _item(context, Icons.access_time_filled_rounded, 'অ্যাটেন্ডেন্স',
                      AppColors.green, () => context.go(StudentRouteList.attendance_history.route)),
                  _item(context, Icons.assignment_turned_in_rounded, 'রেজাল্ট',
                      AppColors.purple, () => context.go(StudentRouteList.result_history.route)),
                  _item(context, Icons.menu_book_rounded, 'হোমওয়ার্ক',
                      AppColors.pink, () => context.go(StudentRouteList.homework_history.route)),
                  _item(context, Icons.fact_check_rounded, 'টাস্ক রিপোর্ট',
                      AppColors.primaryDeep, () => context.go(StudentRouteList.class_task_report.route)),
                  _item(context, Icons.monetization_on_rounded, 'পেমেন্ট',
                      AppColors.orange, () => context.go(StudentRouteList.payment_history.route)),
                  _item(context, Icons.settings_rounded, 'সেটিংস',
                      AppColors.muted, () => context.go(StudentRouteList.settings.route)),
                  const Divider(height: 20, indent: 16, endIndent: 16),
                  _item(context, Icons.logout_rounded, 'লগ আউট',
                      AppColors.danger, () => _logout(context), danger: true),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                  'Coaching Sheba • Proxima IT Lab',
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            padding: const EdgeInsets.all(8),
            child: const ServerLogo(size: 46),
          ),
          const SizedBox(height: 14),
          const Text(
            'Coaching Sheba',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Student Portal',
            style: TextStyle(
              color: Colors.white.withOpacity(0.85),
              fontSize: 12.5,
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
