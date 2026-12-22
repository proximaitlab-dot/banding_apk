import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_class_schedules.dart';
import '../../../../../core/usecases/usecase.dart';
import 'class_schedule_event.dart';
import 'class_schedule_state.dart';

class ClassScheduleBloc extends Bloc<ClassScheduleEvent, ClassScheduleState> {
  final GetClassSchedules getClassSchedules;

  ClassScheduleBloc({required this.getClassSchedules})
    : super(ClassScheduleInitial()) {
    on<GetClassSchedulesEvent>(_onGetClassSchedules);
  }

  Future<void> _onGetClassSchedules(
    GetClassSchedulesEvent event,
    Emitter<ClassScheduleState> emit,
  ) async {
    emit(ClassScheduleLoading());
    final result = await getClassSchedules(NoParams());
    result.fold(
      (failure) => emit(const ClassScheduleError(message: 'Server Failure')),
      (schedules) => emit(ClassScheduleLoaded(schedules: schedules)),
    );
  }
}
