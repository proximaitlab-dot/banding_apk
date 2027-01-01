import 'package:flutter/material.dart';
import '../../../../../core/widgets/app_error_view.dart';
import '../../../../../core/widgets/app_drawer.dart';
import '../../../../../core/i18n/app_lang.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/di/injection_container.dart';
import '../../../../../core/theme/colors.dart';
import '../../../../../core/widgets/app_bottom_nav.dart';
import '../../../../../core/widgets/blue_app_bar.dart';
import '../../data/notification_read_store.dart';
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
      drawer: const AppDrawer(),
        backgroundColor: AppColors.background,
        appBar: blueAppBar(context, tr('notices')),
        bottomNavigationBar: const AppBottomNav(currentIndex: -1),
        body: const _NoticesView(),
      ),
    );
  }
}

class _NoticesView extends StatelessWidget {
  const _NoticesView();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _filters(),
        Expanded(
          child: BlocConsumer<NotificationBloc, NotificationState>(
            // নোটিশ লিস্ট খুললেই "দেখা হয়েছে" ধরে লোকালি read মার্ক করি → badge count কমবে
            listener: (context, state) {
              if (state is NotificationLoaded && state.items.isNotEmpty) {
                NotificationReadStore.markRead(
                    state.items.map((e) => e.id));
              }
            },
            builder: (context, state) {
              if (state is NotificationLoading || state is NotificationInitial) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state is NotificationError) {
                return AppErrorView(message: state.message, onRetry: () => context.read<NotificationBloc>().add(LoadNotifications()));
              }
              if (state is NotificationLoaded) {
                if (state.items.isEmpty) return _empty();
                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () async =>
                      context.read<NotificationBloc>().add(LoadNotifications()),
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    itemCount: state.items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => _NoticeRow(
                      item: state.items[i],
                      onTap: () => _showDetail(context, state.items[i]),
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ],
    );
  }

  void _showDetail(BuildContext context, NotificationItem item) {
    NotificationReadStore.markRead([item.id]);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: Text(item.title,
            style: const TextStyle(
                fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.ink)),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (item.message.isNotEmpty)
                Text(item.message,
                    style: const TextStyle(fontSize: 13.5, color: AppColors.ink)),
              if (item.createdAt.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(item.createdAt,
                    style: const TextStyle(
                        fontSize: 11.5, color: AppColors.muted)),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(tr('close')),
          ),
        ],
      ),
    );
  }

  Widget _filters() {
    const chips = ['All', 'General', 'Exam', 'Others'];
    return SizedBox(
      height: 50,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: chips.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final sel = i == 0;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: sel ? AppColors.buttonGradient : null,
              color: sel ? null : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: sel ? Colors.transparent : AppColors.line),
            ),
            child: Text(chips[i],
                style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: sel ? Colors.white : AppColors.muted)),
          );
        },
      ),
    );
  }

  Widget _empty() => ListView(
        children: [
          SizedBox(height: 120),
          Icon(Icons.notifications_off_outlined,
              size: 56, color: Color(0xFFCBD5E1)),
          SizedBox(height: 12),
          Center(
            child: Text(tr('no_notices'),
                style: TextStyle(
                    color: Color(0xFF94A3B8), fontWeight: FontWeight.w600)),
          ),
        ],
      );

  Widget _error(BuildContext context, String msg) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline_rounded,
                  color: AppColors.danger, size: 56),
              const SizedBox(height: 14),
              Text(msg,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.muted)),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: () =>
                    context.read<NotificationBloc>().add(LoadNotifications()),
                icon: const Icon(Icons.refresh_rounded),
                label: Text(tr('try_again')),
              ),
            ],
          ),
        ),
      );
}

class _NoticeRow extends StatelessWidget {
  final NotificationItem item;
  final VoidCallback? onTap;
  const _NoticeRow({required this.item, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
                color: AppColors.danger.withOpacity(0.12),
                borderRadius: BorderRadius.circular(11)),
            child: const Icon(Icons.campaign_rounded,
                color: AppColors.danger, size: 23),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink)),
                if (item.message.isNotEmpty || item.createdAt.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    item.message.isNotEmpty ? item.message : item.createdAt,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
                  ),
                ],
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
        ],
      ),
      ),
    );
  }
}
