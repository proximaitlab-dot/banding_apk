import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../constants/student_route_list.dart';
import '../i18n/app_lang.dart';
import '../theme/colors.dart';

/// Home page footer — Home · Result · Payment · Attendance · Profile.
/// currentIndex: 0=Home, 1=Result, 2=Payment, 3=Attendance, 4=Profile।
/// -1 দিলে কোনো ট্যাব হাইলাইট হবে না (footer-বহির্ভূত পেজের জন্য)।
class AppBottomNav extends StatelessWidget {
  final int currentIndex;
  const AppBottomNav({super.key, this.currentIndex = 0});

  void _go(BuildContext context, int index) {
    if (index == currentIndex) return;
    switch (index) {
      case 0:
        context.go(StudentRouteList.dashboard.route);
        break;
      case 1:
        context.go(StudentRouteList.result_history.route);
        break;
      case 2:
        context.go(StudentRouteList.payment_history.route);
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
              _item(context, 0, Icons.home_rounded, Icons.home_outlined, tr('home')),
              _item(context, 1, Icons.emoji_events_rounded,
                  Icons.emoji_events_outlined, tr('result')),
              _item(context, 2, Icons.account_balance_wallet_rounded,
                  Icons.account_balance_wallet_outlined, tr('payment')),
              _item(context, 3, Icons.event_available_rounded,
                  Icons.event_available_outlined, tr('attend_short')),
              _item(context, 4, Icons.person_rounded,
                  Icons.person_outline_rounded, tr('profile')),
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
            Icon(on ? active : inactive, color: color, size: 23),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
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
