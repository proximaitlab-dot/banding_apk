import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/di/injection_container.dart';
import '../../../../../core/theme/colors.dart';
import '../../../../../core/widgets/app_bottom_nav.dart';
import '../../../../../core/widgets/app_back_button.dart';
import '../../domain/entities/notification_item.dart';
import '../bloc/notification_bloc.dart';
import '../bloc/notification_event.dart';
import '../bloc/notification_state.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<NotificationBloc>()..add(LoadNotifications()),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Notifications'),
          leading: const AppBackButton(),
        ),
        body: const _NotificationsView(),
        bottomNavigationBar: const AppBottomNav(),
      ),
    );
  }
}

class _NotificationsView extends StatelessWidget {
  const _NotificationsView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotificationBloc, NotificationState>(
      builder: (context, state) {
        if (state is NotificationLoading || state is NotificationInitial) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is NotificationError) {
          return _errorView(context, state.message);
        }
        if (state is NotificationLoaded) {
          if (state.items.isEmpty) {
            return _emptyView();
          }
          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async =>
                context.read<NotificationBloc>().add(LoadNotifications()),
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: state.items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) => _NotifCard(item: state.items[i]),
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _emptyView() => ListView(
        children: const [
          SizedBox(height: 130),
          Icon(Icons.notifications_off_outlined,
              size: 58, color: Color(0xFFCBD5E1)),
          SizedBox(height: 12),
          Center(
            child: Text(
              'No notifications yet',
              style: TextStyle(
                color: Color(0xFF94A3B8),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      );

  Widget _errorView(BuildContext context, String message) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline_rounded,
                  color: AppColors.danger, size: 56),
              const SizedBox(height: 14),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: () =>
                    context.read<NotificationBloc>().add(LoadNotifications()),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
}

class _NotifCard extends StatelessWidget {
  final NotificationItem item;
  const _NotifCard({required this.item});

  (IconData, Color) _visual() {
    switch (item.type.toLowerCase()) {
      case 'exam':
        return (Icons.assignment_rounded, AppColors.orange);
      case 'class':
      case 'live':
        return (Icons.cast_for_education_rounded, AppColors.primary);
      case 'payment':
        return (Icons.payments_rounded, AppColors.green);
      case 'result':
        return (Icons.emoji_events_rounded, AppColors.purple);
      case 'homework':
        return (Icons.menu_book_rounded, AppColors.teal);
      default:
        return (Icons.notifications_rounded, AppColors.primary);
    }
  }

  @override
  Widget build(BuildContext context) {
    final (icon, color) = _visual();
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: item.isRead ? AppColors.card : const Color(0xFFF2F7FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: item.isRead ? AppColors.line : AppColors.primary.withOpacity(0.25),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    if (!item.isRead)
                      Container(
                        width: 9,
                        height: 9,
                        margin: const EdgeInsets.only(left: 6, top: 4),
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                if (item.message.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    item.message,
                    style: const TextStyle(
                      fontSize: 12.8,
                      height: 1.35,
                      color: AppColors.muted,
                    ),
                  ),
                ],
                if (item.createdAt.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.schedule_rounded,
                          size: 13, color: Color(0xFF94A3B8)),
                      const SizedBox(width: 5),
                      Text(
                        item.createdAt,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
