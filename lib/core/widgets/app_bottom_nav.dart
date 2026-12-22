import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../constants/student_route_list.dart';
import '../theme/colors.dart';

/// Home page footer — সব স্টুডেন্ট পেজে একই bottom navigation.
class AppBottomNav extends StatelessWidget {
  final int currentIndex;
  const AppBottomNav({super.key, this.currentIndex = 0});

  static const List<Color> _activeColors = [
    AppColors.primary, // ড্যাশবোর্ড
    AppColors.purple, // রুটিন
    AppColors.pink, // হোমওয়ার্ক
    AppColors.teal, // প্রোফাইল
  ];

  void _onTap(BuildContext context, int index) {
    if (index == currentIndex) return;
    switch (index) {
      case 0:
        context.go(StudentRouteList.dashboard.route);
        break;
      case 1:
        context.go(StudentRouteList.class_schedule.route);
        break;
      case 2:
        context.go(StudentRouteList.homework_history.route);
        break;
      case 3:
        context.go('/student-profile');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final safeIndex = (currentIndex >= 0 && currentIndex <= 3)
        ? currentIndex
        : 0;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 15,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: safeIndex,
        onTap: (index) => _onTap(context, index),
        backgroundColor: Colors.white,
        type: BottomNavigationBarType.fixed,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        showUnselectedLabels: true,
        elevation: 0,
        selectedItemColor: _activeColors[safeIndex],
        unselectedItemColor: Colors.grey.shade400,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard_rounded, color: _activeColors[0]),
            label: 'ড্যাশবোর্ড',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.calendar_month_outlined),
            activeIcon: Icon(
              Icons.calendar_month_rounded,
              color: _activeColors[1],
            ),
            label: 'রুটিন',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.menu_book_outlined),
            activeIcon: Icon(Icons.menu_book_rounded, color: _activeColors[2]),
            label: 'হোমওয়ার্ক',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_outline_rounded),
            activeIcon: Icon(Icons.person_rounded, color: _activeColors[3]),
            label: 'প্রোফাইল',
          ),
        ],
      ),
    );
  }
}
