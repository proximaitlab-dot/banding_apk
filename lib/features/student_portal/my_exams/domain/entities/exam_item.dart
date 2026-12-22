import 'package:equatable/equatable.dart';

class ExamItem extends Equatable {
  final int id;
  final String title;
  final String className;
  final String subjectName;
  final String examMode; // live | physical
  final String examDate;
  final String startAt;
  final int durationMinutes;
  final String totalMarks;
  final String passMarks;
  final String status; // draft | published
  final String resultMode; // instant | after_end | manual
  final String webUrl; // open on web to attend

  const ExamItem({
    required this.id,
    required this.title,
    required this.className,
    required this.subjectName,
    required this.examMode,
    required this.examDate,
    required this.startAt,
    required this.durationMinutes,
    required this.totalMarks,
    required this.passMarks,
    required this.status,
    required this.resultMode,
    required this.webUrl,
  });

  @override
  List<Object?> get props => [
    id,
    title,
    className,
    subjectName,
    examMode,
    examDate,
    startAt,
    durationMinutes,
    totalMarks,
    passMarks,
    status,
    resultMode,
    webUrl,
  ];
}
