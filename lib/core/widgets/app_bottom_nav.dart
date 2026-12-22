import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../constants/student_route_list.dart';
import '../theme/colors.dart';

/// Home page footer — সব স্টুডেন্ট পেজে একই bottom navigation.
/// ডিজাইন: Home · Routine · (মাঝে elevated grid) · Attend · Profile
class AppBottomNav extends StatelessWidget {
  /// 0=Home, 1=Routine, 2=Grid(center), 3=Attend, 4=Profile
  final int currentIndex;
  const AppBottomNav({super.key, this.currentIndex = 0});

  void _go(BuildContext context, int index) {
    if (index == currentIndex) return;
    switch (index) {
      case 0:
      case 2:
        context.go(StudentRouteList.dashboard.route);
        break;
      case 1:
        context.go(StudentRouteList.class_schedule.route);
        break;
      case 3:
        context.go(StudentRouteList.attendance_history.route);
        break;
      case 4:
        context.go('/student-profile');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 18,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 66,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _item(context, 0, Icons.home_rounded, Icons.home_outlined, 'Home'),
              _item(context, 1, Icons.calendar_month_rounded,
                  Icons.calendar_month_outlined, 'Routine'),
              _centerButton(context),
              _item(context, 3, Icons.access_time_filled_rounded,
                  Icons.access_time_rounded, 'Attend'),
              _item(context, 4, Icons.person_rounded,
                  Icons.person_outline_rounded, 'Profile'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _item(BuildContext context, int index, IconData active,
      IconData inactive, String label) {
    final bool isActive = index == currentIndex;
    final Color color = isActive ? AppColors.primary : Colors.grey.shade400;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _go(context, index),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(isActive ? active : inactive, color: color, size: 24),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _centerButton(BuildContext context) {
    return Expanded(
      child: Center(
        child: Transform.translate(
          offset: const Offset(0, -8),
          child: GestureDetector(
            onTap: () => _go(context, 2),
            child: Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                gradient: AppColors.buttonGradient,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Icon(
                Icons.grid_view_rounded,
                color: Colors.white,
                size: 26,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
