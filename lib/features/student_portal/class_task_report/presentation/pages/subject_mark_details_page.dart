import 'package:flutter/material.dart';
import '../../../../../core/widgets/app_drawer.dart';
import '../../../../../core/widgets/app_bottom_nav.dart';
import '../../../../../core/widgets/blue_app_bar.dart';

import '../../domain/entities/subject_mark.dart';

class SubjectMarkDetailsPage extends StatelessWidget {
  final SubjectMark subject;
  final String monthName;

  const SubjectMarkDetailsPage({
    super.key,
    required this.subject,
    required this.monthName,
  });

  @override
  Widget build(BuildContext context) {
    final dayNumbers = _resolveSortedDays(subject);

    return Scaffold(
      drawer: const AppDrawer(),
      backgroundColor: const Color(0xFFF2F7F6),
      appBar: blueAppBar(context, subject.subjectName),
      bottomNavigationBar: const AppBottomNav(currentIndex: -1),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE9F6F3), Color(0xFFF7FBFA), Color(0xFFEFF4FB)],
          ),
        ),
        child: dayNumbers.isEmpty
            ? Center(
                child: Text(
                  'No day-wise details found',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: dayNumbers.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final day = dayNumbers[index];
                  final details = _buildDayDetails(day: day, subject: subject);

                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.96),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFD0E3DF)),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x1A17514A),
                          blurRadius: 14,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Day ${day.toString().padLeft(2, '0')} - $monthName',
                                style: const TextStyle(
                                  fontSize: 15,
                                  color: Color(0xFF1D4441),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              _buildStatusChip(details.taskStatus),
                            ],
                          ),
                          const SizedBox(height: 10),
                          _buildInfoRow('Task Status', details.taskStatus),
                          const SizedBox(height: 6),
                          _buildInfoRow('Marks', details.marks),
                          const SizedBox(height: 6),
                          _buildInfoRow(
                            'Teacher Remarks',
                            details.teacherRemarks,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }

  List<int> _resolveSortedDays(SubjectMark subjectMark) {
    final days = <int>[];
    for (final entry in subjectMark.dailyMarks.entries) {
      final rawMark = entry.value.trim();
      if (rawMark.isEmpty) {
        continue;
      }

      final key = entry.key;
      final day = int.tryParse(key.trim());
      if (day != null && day >= 1 && day <= 31) {
        days.add(day);
      }
    }
    days.sort();
    return days;
  }

  _DayDetails _buildDayDetails({
    required int day,
    required SubjectMark subject,
  }) {
    final dayKey = day.toString();
    final paddedDayKey = dayKey.padLeft(2, '0');

    final rawMark =
        subject.dailyMarks[dayKey] ?? subject.dailyMarks[paddedDayKey] ?? '';
    final mark = rawMark.trim();

    final status = mark.isEmpty
        ? 'No Task'
        : mark.toUpperCase() == 'A'
        ? 'Absent'
        : 'Completed';

    return _DayDetails(
      taskStatus: status,
      marks: mark.isEmpty ? '-' : mark,
      teacherRemarks: mark.isEmpty ? '-' : 'N/A',
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: TextStyle(
              color: Colors.grey[700],
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusChip(String taskStatus) {
    final normalized = taskStatus.toLowerCase();
    final Color color = normalized == 'completed'
        ? Colors.teal
        : normalized == 'absent'
        ? Colors.red
        : Colors.grey;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        taskStatus,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _DayDetails {
  final String taskStatus;
  final String marks;
  final String teacherRemarks;

  const _DayDetails({
    required this.taskStatus,
    required this.marks,
    required this.teacherRemarks,
  });
}
