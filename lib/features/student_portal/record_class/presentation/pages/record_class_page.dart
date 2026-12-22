import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../core/di/injection_container.dart';
import '../../../../../core/theme/colors.dart';
import '../../../../../core/widgets/app_bottom_nav.dart';
import '../../domain/entities/record_class_item.dart';
import '../bloc/record_class_bloc.dart';
import '../bloc/record_class_event.dart';
import '../bloc/record_class_state.dart';

class RecordClassPage extends StatelessWidget {
  const RecordClassPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<RecordClassBloc>()..add(LoadRecordClasses()),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Recorded Class'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ),
        body: const _RecordClassView(),
        bottomNavigationBar: const AppBottomNav(),
      ),
    );
  }
}

class _RecordClassView extends StatelessWidget {
  const _RecordClassView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RecordClassBloc, RecordClassState>(
      builder: (context, state) {
        if (state is RecordClassLoading || state is RecordClassInitial) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is RecordClassError) {
          return _errorView(context, state.message);
        }
        if (state is RecordClassLoaded) {
          if (state.classes.isEmpty) {
            return _emptyView();
          }
          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async =>
                context.read<RecordClassBloc>().add(LoadRecordClasses()),
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(18),
              itemCount: state.classes.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (_, i) => _RecordCard(item: state.classes[i]),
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
      const Icon(
        Icons.video_library_outlined,
        size: 56,
        color: Color(0xFFCBD5E1),
      ),
      const SizedBox(height: 12),
      const Center(
        child: Text(
          'No recorded class available',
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
                context.read<RecordClassBloc>().add(LoadRecordClasses()),
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Try Again'),
          ),
        ],
      ),
    ),
  );
}

class _RecordCard extends StatelessWidget {
  final RecordClassItem item;
  const _RecordCard({required this.item});

  Future<void> _watch(BuildContext context) async {
    final uri = Uri.tryParse(item.link);
    if (uri == null || item.link.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No video link.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open the video.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open the video.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final meta = <String>[
      if (item.className.isNotEmpty) item.className,
      if (item.subjectName.isNotEmpty) item.subjectName,
    ];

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
                  color: AppColors.purple.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.play_circle_fill_rounded,
                  color: AppColors.purple,
                  size: 24,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                    if (meta.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        meta.join('  •  '),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (item.description.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              item.description,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12.5, color: Color(0xFF475569)),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            runSpacing: 6,
            children: [
              if (item.teacherName.isNotEmpty)
                _meta(Icons.person_rounded, item.teacherName),
              if (item.duration > 0)
                _meta(Icons.timelapse_rounded, '${item.duration} min'),
              if (item.date.isNotEmpty) _meta(Icons.event_rounded, item.date),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: GestureDetector(
              onTap: item.hasVideo ? () => _watch(context) : null,
              child: Container(
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: item.hasVideo ? AppColors.buttonGradient : null,
                  color: item.hasVideo ? null : const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.play_arrow_rounded,
                      size: 20,
                      color: item.hasVideo
                          ? Colors.white
                          : const Color(0xFF94A3B8),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      item.hasVideo ? 'Watch Now' : 'No Video',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: item.hasVideo
                            ? Colors.white
                            : const Color(0xFF94A3B8),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _meta(IconData icon, String text) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 15, color: AppColors.muted),
      const SizedBox(width: 6),
      Text(
        text,
        style: const TextStyle(fontSize: 12, color: Color(0xFF475569)),
      ),
    ],
  );
}
