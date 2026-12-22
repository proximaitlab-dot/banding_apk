import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../core/di/injection_container.dart';
import '../../../../../core/theme/colors.dart';
import '../../../../../core/widgets/app_bottom_nav.dart';
import '../../domain/entities/live_class_item.dart';
import '../bloc/live_class_bloc.dart';
import '../bloc/live_class_event.dart';
import '../bloc/live_class_state.dart';

class LiveClassPage extends StatelessWidget {
  const LiveClassPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<LiveClassBloc>()..add(LoadLiveClasses()),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Live Class'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ),
        body: const _LiveClassView(),
        bottomNavigationBar: const AppBottomNav(),
      ),
    );
  }
}

class _LiveClassView extends StatelessWidget {
  const _LiveClassView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LiveClassBloc, LiveClassState>(
      builder: (context, state) {
        if (state is LiveClassLoading || state is LiveClassInitial) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is LiveClassError) {
          return _errorView(context, state.message);
        }
        if (state is LiveClassLoaded) {
          if (state.classes.isEmpty) {
            return _emptyView();
          }
          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async =>
                context.read<LiveClassBloc>().add(LoadLiveClasses()),
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(18),
              itemCount: state.classes.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (_, i) => _LiveClassCard(item: state.classes[i]),
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _emptyView() => ListView(
    children: [
      const SizedBox(height: 120),
      Icon(Icons.videocam_off_rounded, size: 56, color: const Color(0xFFCBD5E1)),
      const SizedBox(height: 12),
      const Center(
        child: Text(
          'No live class available',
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
          const Icon(
            Icons.error_outline_rounded,
            color: AppColors.danger,
            size: 56,
          ),
          const SizedBox(height: 14),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: () =>
                context.read<LiveClassBloc>().add(LoadLiveClasses()),
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Try Again'),
          ),
        ],
      ),
    ),
  );
}

class _LiveClassCard extends StatelessWidget {
  final LiveClassItem item;
  const _LiveClassCard({required this.item});

  Color get _statusColor {
    if (item.isLive) return AppColors.success;
    if (item.isEnded) return AppColors.muted;
    return AppColors.warning;
  }

  String get _statusText {
    if (item.isLive) return 'LIVE';
    if (item.isEnded) return 'ENDED';
    return 'UPCOMING';
  }

  String _formatTime() {
    if (item.startTime.isEmpty) return '';
    try {
      final d = DateTime.parse(item.startTime).toLocal();
      final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
      final m = d.minute.toString().padLeft(2, '0');
      final ap = d.hour < 12 ? 'AM' : 'PM';
      final day = d.day.toString().padLeft(2, '0');
      final mon = d.month.toString().padLeft(2, '0');
      return '$day/$mon/${d.year}  $h:$m $ap';
    } catch (_) {
      return item.startTime;
    }
  }

  Future<void> _join(BuildContext context) async {
    final url = item.joinUrl;
    if (url.isEmpty) {
      _snack(context, 'No join link for this class.');
      return;
    }
    final uri = Uri.tryParse(url);
    if (uri == null) {
      _snack(context, 'Invalid join link.');
      return;
    }
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok && context.mounted) {
        _snack(context, 'Could not open the meeting.');
      }
    } catch (_) {
      if (context.mounted) _snack(context, 'Could not open the meeting.');
    }
  }

  void _snack(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    final subtitleParts = <String>[
      if (item.className.isNotEmpty) item.className,
      if (item.batchName.isNotEmpty) item.batchName,
    ];
    final canJoin = !item.isEnded && item.joinUrl.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withOpacity(0.05),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.videocam_rounded,
                  color: AppColors.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.subjectName.isNotEmpty ? item.subjectName : item.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                    if (item.subjectName.isNotEmpty && item.title.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: _statusColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _statusText,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: _statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (subtitleParts.isNotEmpty)
            _infoRow(Icons.group_rounded, subtitleParts.join('  •  ')),
          if (_formatTime().isNotEmpty) ...[
            const SizedBox(height: 8),
            _infoRow(Icons.schedule_rounded, _formatTime()),
          ],
          if (item.duration > 0) ...[
            const SizedBox(height: 8),
            _infoRow(Icons.timelapse_rounded, '${item.duration} min'),
          ],
          if (item.method == 1 && item.zoomMeetingId.isNotEmpty) ...[
            const SizedBox(height: 8),
            _infoRow(
              Icons.meeting_room_rounded,
              'ID: ${item.zoomMeetingId}'
                  '${item.zoomPassword.isNotEmpty ? '   •   Pass: ${item.zoomPassword}' : ''}',
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: GestureDetector(
              onTap: canJoin ? () => _join(context) : null,
              child: Container(
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: canJoin ? AppColors.buttonGradient : null,
                  color: canJoin ? null : const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Text(
                  item.isEnded ? 'Class Ended' : 'Join Now',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: canJoin ? Colors.white : const Color(0xFF94A3B8),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) => Row(
    children: [
      Icon(icon, size: 16, color: AppColors.muted),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          text,
          style: const TextStyle(fontSize: 12.5, color: Color(0xFF475569)),
        ),
      ),
    ],
  );
}
