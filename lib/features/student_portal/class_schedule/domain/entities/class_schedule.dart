import 'package:equatable/equatable.dart';

class ClassSchedule extends Equatable {
  final String id;
  final String subjectName;
  final String teacherName;
  final String startTime;
  final String endTime;
  final String room;
  final String dayName;

  const ClassSchedule({
    required this.id,
    required this.subjectName,
    required this.teacherName,
    required this.startTime,
    required this.endTime,
    required this.room,
    required this.dayName,
  });

  @override
  List<Object?> get props => [
    id,
    subjectName,
    teacherName,
    startTime,
    endTime,
    room,
    dayName,
  ];
}
