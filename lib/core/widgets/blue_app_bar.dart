import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/student_portal/notifications/presentation/bloc/notification_bloc.dart';
import '../../features/student_portal/notifications/presentation/bloc/notification_event.dart';
import '../../features/student_portal/notifications/presentation/bloc/notification_state.dart';
import '../branding/app_branding.dart';
import '../constants/student_route_list.dart';
import '../di/injection_container.dart';
import '../theme/colors.dart';

/// সব পেজে হোমের মতো একই নীল header:
///  বাঁয়ে ☰ menu (drawer খোলে) · অ্যাপের নাম · ডানে 🔔 bell (unread badge সহ)।
/// (menu কাজ করতে Scaffold-এ `drawer: const AppDrawer()` থাকতে হবে।)
PreferredSizeWidget blueAppBar(
  BuildContext context,
  String title, {
  List<Widget>? actions,
  bool showBack = true,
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
      const _NotificationBell(),
      const SizedBox(width: 4),
    ],
  );
}

/// হোমের মতো bell — unread notification count badge দেখায়, ০ হলে লুকায়।
class _NotificationBell extends StatelessWidget {
  const _NotificationBell();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<NotificationBloc>()..add(LoadNotifications()),
      child: BlocBuilder<NotificationBloc, NotificationState>(
        builder: (ctx, state) {
          int count = 0;
          if (state is NotificationLoaded) {
            count = state.items.where((e) => !e.isRead).length;
          }
          return Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_rounded,
                    color: Colors.white),
                onPressed: () =>
                    ctx.push(StudentRouteList.notifications.route),
              ),
              if (count > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: AppColors.danger,
                      shape: BoxShape.circle,
                    ),
                    constraints:
                        const BoxConstraints(minWidth: 16, minHeight: 16),
                    child: Text(
                      count > 99 ? '99+' : '$count',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        height: 1,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
