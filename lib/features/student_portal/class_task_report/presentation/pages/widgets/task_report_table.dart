import 'package:flutter/material.dart';

import '../../../domain/entities/task_report.dart';
import '../subject_mark_details_page.dart';

class TaskReportTable extends StatelessWidget {
  final TaskReport report;

  const TaskReportTable({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    final dayNumbers = _resolveSortedDays();

    if (report.subjects.isEmpty) {
      return Center(
        child: Text(
          'এই মাসে বিষয়ভিত্তিক টাস্ক রিপোর্ট পাওয়া যায়নি',
          style: TextStyle(color: Colors.grey[600]),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 20),
      itemCount: report.subjects.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final subject = report.subjects[index];
        final hasAnyDayMark = subject.dailyMarks.values.any(
          (value) => value.trim().isNotEmpty,
        );

        return Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFCEE2DE)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1F124A45),
                blurRadius: 16,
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
                    Expanded(
                      child: Text(
                        subject.subjectName,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Color(0xFF1B3E3B),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F7F4),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'মোট: ${subject.totalSubjectMark}',
                        style: const TextStyle(
                          color: Color(0xFF0F766E),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (!hasAnyDayMark)
                  Text(
                    'এই বিষয়ে কোনো দিনভিত্তিক নম্বর নেই',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton.icon(
                    onPressed: dayNumbers.isEmpty
                        ? null
                        : () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => SubjectMarkDetailsPage(
                                subject: subject,
                                monthName: report.monthName,
                              ),
                            ),
                          ),
                    icon: const Icon(Icons.visibility_outlined, size: 18),
                    label: const Text('View Details'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF0F766E),
                      side: const BorderSide(color: Color(0xFF9BC9C2)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<int> _resolveSortedDays() {
    final days = <int>{};

    for (final subject in report.subjects) {
      for (final key in subject.dailyMarks.keys) {
        final day = int.tryParse(key.trim());
        if (day != null && day >= 1 && day <= 31) {
          days.add(day);
        }
      }
    }

    final sorted = days.toList()..sort();
    return sorted;
  }
}
