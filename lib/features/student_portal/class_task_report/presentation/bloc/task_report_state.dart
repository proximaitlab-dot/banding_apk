import 'package:equatable/equatable.dart';
import '../../domain/entities/task_report.dart';

abstract class TaskReportState extends Equatable {
  const TaskReportState();

  @override
  List<Object?> get props => [];
}

class TaskReportInitial extends TaskReportState {}

class TaskReportLoading extends TaskReportState {}

class TaskReportLoaded extends TaskReportState {
  final TaskReport report;

  const TaskReportLoaded(this.report);

  @override
  List<Object?> get props => [report];
}

class TaskReportError extends TaskReportState {
  final String message;

  const TaskReportError(this.message);

  @override
  List<Object?> get props => [message];
}
