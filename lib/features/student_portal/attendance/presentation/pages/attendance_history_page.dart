import 'package:flutter/material.dart';
import '../../../../../core/widgets/app_drawer.dart';
import '../../../../../core/i18n/app_lang.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/di/injection_container.dart';
import '../../../../../core/theme/colors.dart';
import '../../../../../core/widgets/app_bottom_nav.dart';
import '../../../../../core/widgets/blue_app_bar.dart';
import '../../domain/entities/attendance.dart';
import '../bloc/attendance_bloc.dart';
import '../bloc/attendance_event.dart';
import '../bloc/attendance_state.dart';

class AttendanceHistoryPage extends StatelessWidget {
  const AttendanceHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AttendanceBloc>()
        ..add(GetAttendanceHistoryEvent(
          month: DateTime.now().month,
          year: DateTime.now().year,
        )),
      child: Scaffold(
      drawer: const AppDrawer(),
        backgroundColor: AppColors.background,
        appBar: blueAppBar(context, tr('attendance')),
        bottomNavigationBar: const AppBottomNav(currentIndex: 3),
        body: const _AttendanceView(),
      ),
    );
  }
}

class _AttendanceView extends StatelessWidget {
  const _AttendanceView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AttendanceBloc, AttendanceState>(
      builder: (context, state) {
        if (state is AttendanceLoading || state is AttendanceInitial) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is AttendanceError) {
          return Center(
            child: Text(state.message,
                style: const TextStyle(color: AppColors.muted)),
          );
        }
        if (state is AttendanceLoaded) {
          final list = state.attendanceList;
          int present = 0, absent = 0, late = 0;
          for (final a in list) {
            final s = a.status.toLowerCase();
            if (s.contains('present')) {
              present++;
            } else if (s.contains('late')) {
              late++;
            } else if (s.contains('absent')) {
              absent++;
            }
          }
          final total = list.length;
          final rate = total == 0 ? 0.0 : present / total;
          final ratePct = (rate * 100).round();

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
            children: [
              _ring(ratePct, rate),
              const SizedBox(height: 24),
              Row(
                children: [
                  _stat('Present', present, AppColors.green),
                  const SizedBox(width: 12),
                  _stat('Absent', absent, AppColors.danger),
                  const SizedBox(width: 12),
                  _stat('Late', late, AppColors.orange),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.trending_up_rounded,
                        color: AppColors.green),
                    SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(tr('attendance_rate'),
                            style: TextStyle(
                                fontSize: 12.5, color: AppColors.muted)),
                        const SizedBox(height: 2),
                        Text('$ratePct%',
                            style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: AppColors.green)),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20),
              if (list.isNotEmpty) ...[
                Text(tr('history'),
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink)),
                const SizedBox(height: 12),
                ...list.map((a) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _row(a),
                    )),
              ] else
                Padding(
                  padding: EdgeInsets.only(top: 20),
                  child: Center(
                    child: Text(tr('no_attendance'),
                        style: TextStyle(color: Color(0xFF94A3B8))),
                  ),
                ),
            ],
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _ring(int pct, double rate) {
    return Center(
      child: SizedBox(
        width: 150,
        height: 150,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 150,
              height: 150,
              child: CircularProgressIndicator(
                value: rate == 0 ? 0.001 : rate,
                strokeWidth: 14,
                strokeCap: StrokeCap.round,
                backgroundColor: AppColors.line,
                valueColor: const AlwaysStoppedAnimation(AppColors.green),
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('$pct%',
                    style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink)),
                Text(tr('present'),
                    style: TextStyle(fontSize: 12.5, color: AppColors.muted)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(String label, int value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration:
                  BoxDecoration(color: color.withOpacity(0.15), shape: BoxShape.circle),
              child: Icon(
                label == 'Present'
                    ? Icons.check_rounded
                    : (label == 'Absent'
                        ? Icons.close_rounded
                        : Icons.schedule_rounded),
                size: 15,
                color: color,
              ),
            ),
            const SizedBox(height: 8),
            Text(label,
                style: const TextStyle(fontSize: 12, color: AppColors.muted)),
            const SizedBox(height: 2),
            Text(value.toString().padLeft(2, '0'),
                style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink)),
          ],
        ),
      ),
    );
  }

  Widget _row(Attendance a) {
    final s = a.status.toLowerCase();
    final color = s.contains('present')
        ? AppColors.green
        : (s.contains('late') ? AppColors.orange : AppColors.danger);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(a.date,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink)),
                if (a.className.isNotEmpty || a.batchName.isNotEmpty)
                  Text(
                    [a.className, a.batchName]
                        .where((e) => e.isNotEmpty)
                        .join(' • '),
                    style:
                        const TextStyle(fontSize: 11.5, color: AppColors.muted),
                  ),
              ],
            ),
          ),
          Text(a.status,
              style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w800, color: color)),
        ],
      ),
    );
  }
}
