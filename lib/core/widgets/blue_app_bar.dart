import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../branding/app_branding.dart';
import '../constants/student_route_list.dart';
import '../theme/colors.dart';

/// সব পেজে হোমের মতো একই নীল header:
///  বাঁয়ে ☰ menu (drawer খোলে) · অ্যাপের নাম · ডানে 🔔 bell (notifications)।
/// (menu কাজ করতে Scaffold-এ `drawer: const AppDrawer()` থাকতে হবে।)
PreferredSizeWidget blueAppBar(
  BuildContext context,
  String title, {
  List<Widget>? actions,
  bool showBack = true, // পিছিয়ে-সামঞ্জস্যের জন্য রাখা
}) {
  return AppBar(
    backgroundColor: AppColors.primary,
    foregroundColor: Colors.white,
    elevation: 0,
    centerTitle: false,
    titleSpacing: 0,
    systemOverlayStyle: SystemUiOverlayStyle.light,
    leading: Builder(
      builder: (ctx) => IconButton(
        icon: const Icon(Icons.menu_rounded, color: Colors.white),
        onPressed: () {
          final scaffold = Scaffold.maybeOf(ctx);
          if (scaffold?.hasDrawer ?? false) {
            scaffold!.openDrawer();
          } else {
            Navigator.of(ctx).maybePop();
          }
        },
      ),
    ),
    title: Text(
      AppBranding.name,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w800,
        color: Colors.white,
      ),
    ),
    actions: [
      ...?actions,
      Builder(
        builder: (ctx) => IconButton(
          icon: const Icon(Icons.notifications_rounded, color: Colors.white),
          onPressed: () =>
              ctx.push(StudentRouteList.notifications.route),
        ),
      ),
      const SizedBox(width: 4),
    ],
  );
}
