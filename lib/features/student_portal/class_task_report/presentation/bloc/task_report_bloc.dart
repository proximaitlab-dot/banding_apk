import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_task_report.dart';
import 'task_report_event.dart';
import 'task_report_state.dart';

class TaskReportBloc extends Bloc<TaskReportEvent, TaskReportState> {
  final GetTaskReport getTaskReport;

  TaskReportBloc({required this.getTaskReport}) : super(TaskReportInitial()) {
    on<GetTaskReportEvent>(_onGetTaskReport);
  }

  Future<void> _onGetTaskReport(
    GetTaskReportEvent event,
    Emitter<TaskReportState> emit,
  ) async {
    emit(TaskReportLoading());

    final result = await getTaskReport(
      month: event.month,
      year: event.year,
      studentId: event.studentId,
    );

    print(result);
    result.fold(
      (failure) => emit(TaskReportError(failure.message)),
      (report) => emit(TaskReportLoaded(report)),
    );
  }
}
