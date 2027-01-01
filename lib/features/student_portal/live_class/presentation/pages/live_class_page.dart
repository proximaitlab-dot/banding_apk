import 'package:flutter/material.dart';
import '../../../../../core/widgets/app_error_view.dart';
import '../../../../../core/widgets/app_drawer.dart';
import '../../../../../core/i18n/app_lang.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/constants/student_route_list.dart';
import '../../../../../core/di/injection_container.dart';
import '../../../../../core/theme/colors.dart';
import '../../../../../core/webview/in_app_viewer_page.dart';
import '../../../../../core/widgets/app_bottom_nav.dart';
import '../../../../../core/widgets/blue_app_bar.dart';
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
      drawer: const AppDrawer(),
        backgroundColor: AppColors.background,
        appBar: blueAppBar(context, 'Live Class', actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month_rounded, color: Colors.white),
            onPressed: () =>
                context.pushNamed(StudentRouteList.class_schedule.name),
          ),
        ]),
        body: const _LiveClassView(),
        bottomNavigationBar: const AppBottomNav(currentIndex: -1),
      ),
    );
  }
}

class _LiveClassView extends StatelessWidget {
  const _LiveClassView();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _tabs(context),
        Expanded(
          child: BlocBuilder<LiveClassBloc, LiveClassState>(
            builder: (context, state) {
              if (state is LiveClassLoading || state is LiveClassInitial) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state is LiveClassError) {
                return AppErrorView(message: state.message, onRetry: () => context.read<LiveClassBloc>().add(LoadLiveClasses()));
              }
              if (state is LiveClassLoaded) {
                if (state.classes.isEmpty) return _emptyView();
                final featured = state.classes.first;
                final rest = state.classes.skip(1).toList();
                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () async =>
                      context.read<LiveClassBloc>().add(LoadLiveClasses()),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                    children: [
                      _FeaturedCard(item: featured),
                      if (rest.isNotEmpty) ...[
                        SizedBox(height: 18),
                        Row(
                          children: [
                            Text(tr('upcoming_classes'),
                                style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.ink)),
                            const Spacer(),
                            Text(tr('see_all'),
                                style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ...rest.map((e) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _MiniCard(item: e),
                            )),
                      ],
                    ],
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

  Widget _tabs(BuildContext context) {
    return Container(
      color: AppColors.background,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              children: [
                Text(tr('upcoming'),
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary)),
                SizedBox(height: 8),
                SizedBox(
                  height: 3,
                  width: 80,
                  child: DecoratedBox(
                      decoration: BoxDecoration(color: AppColors.primary)),
                ),
              ],
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () =>
                  context.push(StudentRouteList.record_class.route),
              child: const Column(
                children: [
                  Text('Recorded',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.muted)),
                  SizedBox(height: 11),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyView() => ListView(
        children: [
          SizedBox(height: 110),
          Icon(Icons.videocam_off_rounded, size: 56, color: Color(0xFFCBD5E1)),
          SizedBox(height: 12),
          Center(
            child: Text(tr('no_live_class'),
                style: TextStyle(
                    color: Color(0xFF94A3B8), fontWeight: FontWeight.w600)),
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
              Text(message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.muted)),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: () =>
                    context.read<LiveClassBloc>().add(LoadLiveClasses()),
                icon: const Icon(Icons.refresh_rounded),
                label: Text(tr('try_again')),
              ),
            ],
          ),
        ),
      );
}

String _fmtTime(String raw) {
  if (raw.isEmpty) return '';
  try {
    final d = DateTime.parse(raw).toLocal();
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final m = d.minute.toString().padLeft(2, '0');
    final ap = d.hour < 12 ? 'AM' : 'PM';
    return '${d.day} ${_mon(d.month)}, $h:$m $ap';
  } catch (_) {
    return raw;
  }
}

String _mon(int m) => const [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ][m];

void _join(BuildContext context, String url) {
  if (url.isEmpty) return;
  openInApp(context, url, title: 'Live Class', needsMedia: true);
}

class _FeaturedCard extends StatelessWidget {
  final LiveClassItem item;
  const _FeaturedCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final canJoin = !item.isEnded && item.joinUrl.isNotEmpty;
    final title = item.subjectName.isNotEmpty ? item.subjectName : item.title;
    final sub = item.subjectName.isNotEmpty ? item.title : '';
    final badge = item.isLive ? 'Live' : (item.isEnded ? 'Ended' : 'Upcoming');
    final badgeColor =
        item.isLive ? AppColors.green : (item.isEnded ? AppColors.muted : AppColors.orange);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
              color: AppColors.ink.withOpacity(0.05),
              blurRadius: 16,
              offset: const Offset(0, 8)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.event_note_rounded,
                  color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Text(_fmtTime(item.startTime),
                  style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink)),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                    color: badgeColor, borderRadius: BorderRadius.circular(20)),
                child: Text(badge,
                    style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: Colors.white)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(title,
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink)),
          if (sub.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(sub,
                style: const TextStyle(fontSize: 13, color: AppColors.muted)),
          ],
          if (item.className.isNotEmpty || item.batchName.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.15),
                      shape: BoxShape.circle),
                  child: const Icon(Icons.group_rounded,
                      size: 14, color: AppColors.primary),
                ),
                const SizedBox(width: 8),
                Text(
                  [item.className, item.batchName]
                      .where((e) => e.isNotEmpty)
                      .join(' • '),
                  style: const TextStyle(fontSize: 12, color: Color(0xFF475569)),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          GestureDetector(
            onTap: canJoin ? () => _join(context, item.joinUrl) : null,
            child: Container(
              height: 46,
              width: double.infinity,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: canJoin ? AppColors.buttonGradient : null,
                color: canJoin ? null : const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.videocam_rounded,
                      size: 18,
                      color: canJoin ? Colors.white : const Color(0xFF94A3B8)),
                  const SizedBox(width: 8),
                  Text(
                    item.isEnded ? 'Class Ended' : 'Join Google Meet',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color:
                            canJoin ? Colors.white : const Color(0xFF94A3B8)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniCard extends StatelessWidget {
  final LiveClassItem item;
  const _MiniCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final title = item.subjectName.isNotEmpty ? item.subjectName : item.title;
    return GestureDetector(
      onTap: !item.isEnded && item.joinUrl.isNotEmpty
          ? () => _join(context, item.joinUrl)
          : null,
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
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(11)),
              child: const Icon(Icons.event_rounded,
                  color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_fmtTime(item.startTime),
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink)),
                  const SizedBox(height: 3),
                  Text(title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 12.5, color: AppColors.muted)),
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
