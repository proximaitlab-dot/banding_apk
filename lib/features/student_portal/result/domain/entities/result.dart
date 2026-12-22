import 'package:equatable/equatable.dart';

class ResultComponentMark extends Equatable {
  final num? obtained;
  final num? total;

  const ResultComponentMark({this.obtained, this.total});

  @override
  List<Object?> get props => [obtained, total];
}

class Result extends Equatable {
  final int id;
  final String examName;
  final String subjectName;
  final String totalMarks; // Obtained marks
  final num? examTotalMarks; // Total marks for the exam
  final String grade;
  final String gpa;
  final bool isPassed;
  final bool isAbsent;
  final String date;
  final Map<String, ResultComponentMark> componentMarks;

  const Result({
    required this.id,
    required this.examName,
    required this.subjectName,
    required this.totalMarks,
    this.examTotalMarks,
    required this.grade,
    required this.gpa,
    required this.isPassed,
    required this.isAbsent,
    required this.date,
    this.componentMarks = const {},
  });

  @override
  List<Object?> get props => [
    id,
    examName,
    subjectName,
    totalMarks,
    examTotalMarks,
    grade,
    gpa,
    isPassed,
    isAbsent,
    date,
    componentMarks,
  ];
}
