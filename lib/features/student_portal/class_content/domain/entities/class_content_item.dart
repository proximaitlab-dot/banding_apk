import 'package:equatable/equatable.dart';

class ClassContentItem extends Equatable {
  final int id;
  final String title;
  final String className;
  final String subjectName;
  final String batchName;
  final String description;
  final String openUrl; // ready-to-open file/link URL
  final String fileType; // pdf / image / video / link / other
  final String date;

  const ClassContentItem({
    required this.id,
    required this.title,
    required this.className,
    required this.subjectName,
    required this.batchName,
    required this.description,
    required this.openUrl,
    required this.fileType,
    required this.date,
  });

  bool get hasFile => openUrl.trim().isNotEmpty;

  @override
  List<Object?> get props => [
    id,
    title,
    className,
    subjectName,
    batchName,
    description,
    openUrl,
    fileType,
    date,
  ];
}
