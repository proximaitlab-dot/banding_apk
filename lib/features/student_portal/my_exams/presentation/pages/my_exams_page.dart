import 'package:flutter/material.dart';
import '../../../../../core/widgets/app_error_view.dart';
import '../../../../../core/widgets/app_drawer.dart';
import '../../../../../core/i18n/app_lang.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../core/di/injection_container.dart';
import '../../../../../core/theme/colors.dart';
import '../../../../../core/widgets/app_bottom_nav.dart';
import '../../../../../core/widgets/blue_app_bar.dart';
import '../../domain/entities/exam_item.dart';
import '../bloc/exam_bloc.dart';
import '../bloc/exam_event.dart';
import '../bloc/exam_state.dart';

class MyExamsPage extends StatelessWidget {
  const MyExamsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ExamBloc>()..add(LoadMyExams()),
      child: Scaffold(
      drawer: const AppDrawer(),
        backgroundColor: AppColors.background,
        appBar: blueAppBar(context, tr('online_exam')),
        body: const _ExamsView(),
        bottomNavigationBar: const AppBottomNav(currentIndex: -1),
      ),
    );
  }
}

class _ExamsView extends StatelessWidget {
  const _ExamsView();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _tabs(),
        _trophyBanner(),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
          child: Row(
            children: [
              Text(tr('available_exams'),
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink)),
              Spacer(),
              Text(tr('see_all'),
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary)),
            ],
          ),
        ),
        Expanded(
          child: BlocBuilder<ExamBloc, ExamState>(
            builder: (context, state) {
              if (state is ExamLoading || state is ExamInitial) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state is ExamError) return AppErrorView(message: state.message, onRetry: () => context.read<ExamBloc>().add(LoadMyExams()));
              if (state is ExamLoaded) {
                if (state.exams.isEmpty) return _emptyView();
                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () async =>
                      context.read<ExamBloc>().add(LoadMyExams()),
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    itemCount: state.exams.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) => _ExamCard(item: state.exams[i]),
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

  Widget _tabs() {
    const tabs = ['Live Exam', 'Practice', 'Past Exam'];
    return Container(
      color: AppColors.background,
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 4),
      child: Row(
        children: List.generate(tabs.length, (i) {
          final on = i == 0;
          return Expanded(
            child: Column(
              children: [
                Text(tabs[i],
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: on ? FontWeight.w800 : FontWeight.w600,
                        color: on ? AppColors.primary : AppColors.muted)),
                const SizedBox(height: 8),
                Container(
                  height: 3,
                  width: 60,
                  color: on ? AppColors.primary : Colors.transparent,
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _trophyBanner() => Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: AppColors.heroGradient,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle),
                child: const Icon(Icons.emoji_events_rounded,
                    color: Colors.white, size: 26),
              ),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tr('live_exam'),
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: Colors.white)),
                    SizedBox(height: 2),
                    Text(tr('take_exam_instant'),
                        style: TextStyle(
                            fontSize: 11.5,
                            color: Colors.white.withOpacity(0.9))),
                  ],
                ),
              ),
            ],
          ),
        ),
      );

  Widget _emptyView() => ListView(
        children: [
          SizedBox(height: 90),
          Icon(Icons.quiz_outlined, size: 56, color: Color(0xFFCBD5E1)),
          SizedBox(height: 12),
          Center(
            child: Text(tr('no_exams'),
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
              SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: () => context.read<ExamBloc>().add(LoadMyExams()),
                icon: const Icon(Icons.refresh_rounded),
                label: Text(tr('try_again')),
              ),
            ],
          ),
        ),
      );
}

class _ExamCard extends StatelessWidget {
  final ExamItem item;
  const _ExamCard({required this.item});

  Future<void> _open(BuildContext context) async {
    final uri = Uri.tryParse(item.webUrl);
    if (uri == null || item.webUrl.isEmpty) return;
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final sub = <String>[
      if (item.subjectName.isNotEmpty) item.subjectName,
      if (item.totalMarks.isNotEmpty) '${item.totalMarks} Marks',
    ].join(' • ');

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
                color: AppColors.orange.withOpacity(0.14),
                borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.assignment_rounded,
                color: AppColors.orange, size: 22),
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
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink)),
                if (sub.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(sub,
                      style: const TextStyle(
                          fontSize: 11.5, color: AppColors.muted)),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: () => _open(context),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
              decoration: BoxDecoration(
                  gradient: AppColors.buttonGradient,
                  borderRadius: BorderRadius.circular(20)),
              child: Text(tr('start'),
                  style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}
