import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../constants/student_route_list.dart';
import '../theme/colors.dart';

/// Home page footer — Home · Courses · Notice · Profile (reference design)।
class AppBottomNav extends StatelessWidget {
  /// 0=Home, 1=Courses, 2=Notice, 3=Profile
  final int currentIndex;
  const AppBottomNav({super.key, this.currentIndex = 0});

  void _go(BuildContext context, int index) {
    if (index == currentIndex) return;
    switch (index) {
      case 0:
        context.go(StudentRouteList.dashboard.route);
        break;
      case 1:
        context.go(StudentRouteList.my_courses.route);
        break;
      case 2:
        context.go(StudentRouteList.notifications.route);
        break;
      case 3:
        context.go('/student-profile');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            children: [
              _item(context, 0, Icons.home_rounded, Icons.home_outlined, 'Home'),
              _item(context, 1, Icons.menu_book_rounded,
                  Icons.menu_book_outlined, 'Courses'),
              _item(context, 2, Icons.notifications_rounded,
                  Icons.notifications_outlined, 'Notice'),
              _item(context, 3, Icons.person_rounded,
                  Icons.person_outline_rounded, 'Profile'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _item(BuildContext context, int index, IconData active,
      IconData inactive, String label) {
    final bool on = index == currentIndex;
    final Color color = on ? AppColors.primary : Colors.grey.shade400;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _go(context, index),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(on ? active : inactive, color: color, size: 24),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
