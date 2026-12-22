import 'package:equatable/equatable.dart';

abstract class TaskReportEvent extends Equatable {
  const TaskReportEvent();

  @override
  List<Object?> get props => [];
}

class GetTaskReportEvent extends TaskReportEvent {
  final int month;
  final int year;
  final int? studentId;

  const GetTaskReportEvent({
    required this.month,
    required this.year,
    this.studentId,
  });

  @override
  List<Object?> get props => [month, year, studentId];
}
