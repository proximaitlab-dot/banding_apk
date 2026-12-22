import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../constants/student_route_list.dart';
import '../theme/colors.dart';

/// Back button — pop করার থাকলে pop, নাহলে dashboard-এ যায় (কালো স্ক্রিন এড়াতে)।
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key});

  static void handle(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(StudentRouteList.dashboard.route);
    }
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(
        Icons.arrow_back_ios_new_rounded,
        size: 20,
        color: AppColors.ink,
      ),
      onPressed: () => handle(context),
    );
  }
}
