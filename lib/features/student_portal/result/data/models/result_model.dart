import '../../domain/entities/result.dart';

class ResultModel extends Result {
  const ResultModel({
    required super.id,
    required super.examName,
    required super.subjectName,
    required super.totalMarks,
    required super.grade,
    required super.gpa,
    required super.isPassed,
    required super.isAbsent,
    required super.date,
    super.examTotalMarks,
    super.componentMarks,
  });

  factory ResultModel.fromJson(Map<String, dynamic> json) {
    final exam = json['exam'] ?? {};
    final componentTotals = _extractComponentTotals(exam);
    final componentObtained = _extractComponentObtained(json);
    final componentMarks = _buildComponentMarks(
      totals: componentTotals,
      obtained: componentObtained,
    );

    // Calculate total marks for the exam if possible, or just leave null
    // Ideally the API would provide this, but we can do a best effort or ignore
    num? examTotal = null;
    try {
      examTotal =
          (exam['mcq_total_marks'] ?? 0) +
          (exam['cq_total_marks'] ?? 0) +
          (exam['other_total_marks'] ?? 0) +
          (exam['written_total_marks'] ?? 0) +
          (exam['only_total_marks'] ?? 0);
    } catch (_) {}

    return ResultModel(
      id: json['id'],
      examName: exam['exam_name'] ?? 'Unknown Exam',
      subjectName: exam['subject_name'] ?? 'Unknown Subject',
      totalMarks: json['total_marks']?.toString() ?? '0',
      grade: json['grade'] ?? 'N/A',
      gpa: json['gpa']?.toString() ?? 'N/A',
      isPassed: _toBool(json['is_passed']),
      isAbsent: _toBool(json['is_absent']),
      date: exam['exam_date'] ?? '',
      examTotalMarks: examTotal,
      componentMarks: componentMarks,
    );
  }

  static Map<String, num?> _extractComponentTotals(dynamic exam) {
    if (exam is! Map) {
      return const {};
    }

    final totals = <String, num?>{};
    for (final entry in exam.entries) {
      final key = '${entry.key}'.trim().toLowerCase();
      if (!key.endsWith('_total_marks')) {
        continue;
      }

      final componentKey = key.replaceAll('_total_marks', '').trim();
      if (componentKey.isEmpty) {
        continue;
      }

      totals[componentKey] = _toNum(entry.value);
    }
    return totals;
  }

  static Map<String, num?> _extractComponentObtained(
    Map<String, dynamic> json,
  ) {
    final obtained = <String, num?>{};

    for (final entry in json.entries) {
      final key = entry.key.trim().toLowerCase();

      if (key == 'total_marks' || key == 'exam') {
        continue;
      }

      if (key.endsWith('_marks')) {
        final componentKey = key.replaceAll('_marks', '').trim();
        if (componentKey.isNotEmpty) {
          obtained[componentKey] = _toNum(entry.value);
        }
      }
    }

    return obtained;
  }

  static Map<String, ResultComponentMark> _buildComponentMarks({
    required Map<String, num?> totals,
    required Map<String, num?> obtained,
  }) {
    final keys = <String>{...totals.keys, ...obtained.keys}.toList()..sort();
    final components = <String, ResultComponentMark>{};

    for (final key in keys) {
      final item = ResultComponentMark(
        obtained: obtained[key],
        total: totals[key],
      );

      if (item.obtained == null && item.total == null) {
        continue;
      }
      components[key] = item;
    }

    return components;
  }

  static num? _toNum(dynamic value) {
    if (value is num) {
      return value;
    }

    final text = '${value ?? ''}'.trim();
    if (text.isEmpty) {
      return null;
    }

    return num.tryParse(text);
  }

  static bool _toBool(dynamic value) {
    if (value is bool) {
      return value;
    }
    if (value is num) {
      return value == 1;
    }
    if (value is String) {
      final text = value.trim().toLowerCase();
      return text == '1' || text == 'true' || text == 'yes' || text == 'y';
    }
    return false;
  }
}
