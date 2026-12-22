import 'package:equatable/equatable.dart';
import 'subject_mark.dart';

class TaskReport extends Equatable {
  final String studentName;
  final String className;
  final String section;
  final String monthName;
  final List<SubjectMark> subjects;
  final int grandTotal;
  final int position;
  final int totalStudents;

  const TaskReport({
    required this.studentName,
    required this.className,
    required this.section,
    required this.monthName,
    required this.subjects,
    required this.grandTotal,
    required this.position,
    required this.totalStudents,
  });

  @override
  List<Object?> get props => [
    studentName,
    className,
    section,
    monthName,
    subjects,
    grandTotal,
    position,
    totalStudents,
  ];
}
