import 'package:flutter/material.dart';

import '../../../../../core/widgets/app_bottom_nav.dart';
import '../../../../../core/widgets/blue_app_bar.dart';
import '../../domain/entities/result.dart';

class ResultDetailsPage extends StatelessWidget {
  final Result result;

  const ResultDetailsPage({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final visibleComponents = _visibleComponentEntries();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: blueAppBar(context, 'Result Details'),
      bottomNavigationBar: const AppBottomNav(currentIndex: 1),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildHeaderCard(),
          const SizedBox(height: 12),
          _buildDetailCard(
            title: 'Exam Information',
            items: [
              _InfoItem(label: 'Exam', value: result.examName),
              _InfoItem(label: 'Subject', value: result.subjectName),
              _InfoItem(
                label: 'Date',
                value: result.date.isEmpty ? 'N/A' : result.date,
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildDetailCard(
            title: 'Score Summary',
            items: [
              _InfoItem(label: 'Obtained Marks', value: result.totalMarks),
              _InfoItem(
                label: 'Exam Total Marks',
                value: result.examTotalMarks?.toString() ?? 'N/A',
              ),
              _InfoItem(label: 'Grade', value: result.grade),
              _InfoItem(label: 'GPA', value: result.gpa),
              _InfoItem(label: 'Status', value: _statusLabel()),
            ],
          ),
          if (visibleComponents.isNotEmpty) ...[
            const SizedBox(height: 12),
            _buildDetailCard(
              title: 'Exam Components',
              items: visibleComponents
                  .map(
                    (entry) => _InfoItem(
                      label: entry.key.toUpperCase(),
                      value: _buildComponentValue(entry.value),
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2563EB), Color(0xFF1E40AF)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            result.subjectName,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            result.examName,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailCard({
    required String title,
    required List<_InfoItem> items,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFDCE6F7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E3A8A),
            ),
          ),
          const SizedBox(height: 10),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  SizedBox(
                    width: 130,
                    child: Text(
                      item.label,
                      style: const TextStyle(
                        color: Color(0xFF4B5563),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      item.value,
                      style: const TextStyle(
                        color: Color(0xFF111827),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _statusLabel() {
    if (result.isAbsent) {
      return 'ABSENT';
    }
    if (result.isPassed) {
      return 'PASSED';
    }
    return 'FAILED';
  }

  List<MapEntry<String, ResultComponentMark>> _visibleComponentEntries() {
    return result.componentMarks.entries.where((entry) {
      final obtained = entry.value.obtained ?? 0;
      final total = entry.value.total ?? 0;
      return obtained > 0 || total > 0;
    }).toList();
  }

  String _buildComponentValue(ResultComponentMark component) {
    final obtained = _formatNum(component.obtained);
    final total = _formatNum(component.total);

    if (obtained == 'N/A' && total == 'N/A') {
      return 'N/A';
    }
    if (total == 'N/A') {
      return obtained;
    }
    if (obtained == 'N/A') {
      return '- / $total';
    }
    return '$obtained / $total';
  }

  String _formatNum(num? value) {
    if (value == null) {
      return 'N/A';
    }
    if (value % 1 == 0) {
      return value.toInt().toString();
    }
    return value.toString();
  }
}

class _InfoItem {
  final String label;
  final String value;

  const _InfoItem({required this.label, required this.value});
}
