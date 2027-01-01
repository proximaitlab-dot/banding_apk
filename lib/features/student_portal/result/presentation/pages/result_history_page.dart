import 'package:flutter/material.dart';
import '../../../../../core/widgets/app_drawer.dart';
import '../../../../../core/i18n/app_lang.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/di/injection_container.dart';
import '../../../../../core/theme/colors.dart';
import '../../../../../core/widgets/app_bottom_nav.dart';
import '../../../../../core/widgets/blue_app_bar.dart';
import '../../domain/entities/result.dart';
import '../bloc/result_bloc.dart';
import '../bloc/result_event.dart';
import '../bloc/result_state.dart';
import 'result_details_page.dart';

class ResultHistoryPage extends StatelessWidget {
  const ResultHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return BlocProvider(
      create: (_) => sl<ResultBloc>()
        ..add(GetResultHistoryEvent(month: now.month, year: now.year)),
      child: Scaffold(
      drawer: const AppDrawer(),
        backgroundColor: AppColors.background,
        appBar: blueAppBar(context, tr('exam_result')),
        bottomNavigationBar: const AppBottomNav(currentIndex: 1),
        body: const _ResultView(),
      ),
    );
  }
}

class _ResultView extends StatelessWidget {
  const _ResultView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ResultBloc, ResultState>(
      builder: (context, state) {
        if (state is ResultLoading || state is ResultInitial) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is ResultError) {
          return Center(
            child: Text(state.message,
                style: const TextStyle(color: AppColors.muted)),
          );
        }
        if (state is ResultLoaded) {
          if (state.resultList.isEmpty) {
            return Center(
              child: Text(tr('no_result'),
                  style: TextStyle(
                      color: Color(0xFF94A3B8), fontWeight: FontWeight.w600)),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: state.resultList.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) => _ResultCard(result: state.resultList[i]),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}

class _ResultCard extends StatelessWidget {
  final Result result;
  const _ResultCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final passed = result.isPassed && !result.isAbsent;
    final statusColor = result.isAbsent
        ? AppColors.muted
        : (passed ? AppColors.green : AppColors.danger);
    final total = result.examTotalMarks?.toString() ?? '';

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ResultDetailsPage(result: result)),
      ),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: AppColors.ink.withOpacity(0.05),
                blurRadius: 14,
                offset: const Offset(0, 6)),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14)),
              child: Icon(
                result.isAbsent
                    ? Icons.event_busy_rounded
                    : (passed
                        ? Icons.emoji_events_rounded
                        : Icons.sentiment_dissatisfied_rounded),
                color: statusColor,
                size: 26,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    result.examName.isNotEmpty ? result.examName : 'Exam',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink),
                  ),
                  if (result.subjectName.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(result.subjectName,
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.muted)),
                  ],
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(8)),
                        child: Text(
                          result.isAbsent
                              ? 'Absent'
                              : (passed ? 'Passed' : 'Failed'),
                          style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: statusColor),
                        ),
                      ),
                      if (result.grade.isNotEmpty) ...[
                        SizedBox(width: 8),
                        Text('${tr('grade')}: ${result.grade}',
                            style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF475569))),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  result.totalMarks,
                  style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary),
                ),
                if (total.isNotEmpty)
                  Text('/ $total',
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.muted)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
