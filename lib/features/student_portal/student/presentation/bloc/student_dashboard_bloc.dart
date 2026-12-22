import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_student_dashboard_data.dart';
import 'student_dashboard_state.dart';

class StudentDashboardBloc
    extends Bloc<StudentDashboardEvent, StudentDashboardState> {
  final GetStudentDashboardData getStudentDashboardData;

  StudentDashboardBloc({required this.getStudentDashboardData})
    : super(StudentDashboardInitial()) {
    on<LoadStudentDashboardData>(_onLoadDashboardData);
  }

  Future<void> _onLoadDashboardData(
    LoadStudentDashboardData event,
    Emitter<StudentDashboardState> emit,
  ) async {
    // যদি আগে থেকেই ডেটা থাকে এবং আপনি আবার লোড করতে না চান
    if (state is StudentDashboardSuccess) return;
    emit(StudentDashboardLoading());
    final result = await getStudentDashboardData();
    result.fold(
      (failure) => emit(StudentDashboardFailure(failure.message)),
      (data) => emit(StudentDashboardSuccess(data)),
    );
  }
}
