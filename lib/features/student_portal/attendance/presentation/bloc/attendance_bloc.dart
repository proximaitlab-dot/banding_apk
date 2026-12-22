import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_attendance_history.dart';
import 'attendance_event.dart';
import 'attendance_state.dart';

class AttendanceBloc extends Bloc<AttendanceEvent, AttendanceState> {
  final GetAttendanceHistory getAttendanceHistory;

  AttendanceBloc({required this.getAttendanceHistory})
    : super(AttendanceInitial()) {
    on<GetAttendanceHistoryEvent>(_onGetAttendanceHistory);
  }

  Future<void> _onGetAttendanceHistory(
    GetAttendanceHistoryEvent event,
    Emitter<AttendanceState> emit,
  ) async {
    emit(AttendanceLoading());
    final result = await getAttendanceHistory(
      AttendanceHistoryParams(month: event.month, year: event.year),
    );
    result.fold(
      (failure) => emit(AttendanceError(message: failure.message)),
      (attendanceList) =>
          emit(AttendanceLoaded(attendanceList: attendanceList)),
    );
  }
}
