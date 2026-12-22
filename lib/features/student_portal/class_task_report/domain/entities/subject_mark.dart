import 'package:equatable/equatable.dart';

class SubjectMark extends Equatable {
  final String subjectName;
  final Map<String, String>
  dailyMarks; // Key: Date (1-31), Value: Mark (e.g., '10', 'A', '0')
  final int totalSubjectMark;

  const SubjectMark({
    required this.subjectName,
    required this.dailyMarks,
    required this.totalSubjectMark,
  });

  @override
  List<Object?> get props => [subjectName, dailyMarks, totalSubjectMark];
}
