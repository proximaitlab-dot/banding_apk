import 'package:equatable/equatable.dart';

class Homework extends Equatable {
  final int id;
  final String title;
  final String description;
  final String subject;
  final String homeworkDate;
  final String? mark; // Can be null
  final String submissionStatus; // e.g., 'submitted', 'pending'
  final String? submissionDate;
  final String fileUrl; // homework attachment (খালি হলে download বাটন দেখাবে না)

  const Homework({
    required this.id,
    required this.title,
    required this.description,
    required this.subject,
    required this.homeworkDate,
    this.mark,
    required this.submissionStatus,
    this.submissionDate,
    this.fileUrl = '',
  });

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    subject,
    homeworkDate,
    mark,
    submissionStatus,
    submissionDate,
    fileUrl,
  ];
}
