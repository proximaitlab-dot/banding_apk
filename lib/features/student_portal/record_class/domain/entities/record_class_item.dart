import 'package:equatable/equatable.dart';

class RecordClassItem extends Equatable {
  final int id;
  final String title;
  final String className;
  final String subjectName;
  final String teacherName;
  final String link; // video url (YouTube / drive / mp4)
  final String description;
  final int duration; // minutes
  final String date;

  const RecordClassItem({
    required this.id,
    required this.title,
    required this.className,
    required this.subjectName,
    required this.teacherName,
    required this.link,
    required this.description,
    required this.duration,
    required this.date,
  });

  bool get hasVideo => link.trim().isNotEmpty;

  @override
  List<Object?> get props => [
    id,
    title,
    className,
    subjectName,
    teacherName,
    link,
    description,
    duration,
    date,
  ];
}
