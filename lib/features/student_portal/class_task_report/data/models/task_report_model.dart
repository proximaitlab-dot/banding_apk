import '../../domain/entities/task_report.dart';
import 'subject_mark_model.dart';

class TaskReportModel extends TaskReport {
  const TaskReportModel({
    required super.studentName,
    required super.className,
    required super.section,
    required super.monthName,
    required super.subjects,
    required super.grandTotal,
    required super.position,
    required super.totalStudents,
  });

  factory TaskReportModel.fromJson(Map<String, dynamic> json) {
    return TaskReportModel(
      studentName: json['student_name'] ?? '',
      className: json['class_name'] ?? '',
      section: json['section'] ?? '',
      monthName: json['month_name'] ?? '',
      subjects: (json['subjects'] as List)
          .map((e) => SubjectMarkModel.fromJson(e))
          .toList(),
      grandTotal: _parseInt(json['grand_total']),
      position: _parseInt(json['position']),
      totalStudents: _parseInt(json['total_students']),
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) {
      return value;
    }
    if (value is double) {
      return value.toInt();
    }

    final parsed = int.tryParse('${value ?? ''}'.trim());
    return parsed ?? 0;
  }
}
