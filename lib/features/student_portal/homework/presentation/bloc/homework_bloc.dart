import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_homework_history.dart';
import 'homework_event.dart';
import 'homework_state.dart';

class HomeworkBloc extends Bloc<HomeworkEvent, HomeworkState> {
  final GetHomeworkHistory getHomeworkHistory;

  HomeworkBloc({required this.getHomeworkHistory}) : super(HomeworkInitial()) {
    on<GetHomeworkHistoryEvent>(_onGetHomeworkHistory);
  }

  Future<void> _onGetHomeworkHistory(
    GetHomeworkHistoryEvent event,
    Emitter<HomeworkState> emit,
  ) async {
    emit(HomeworkLoading());
    final result = await getHomeworkHistory(
      page: event.page,
      fromDate: event.fromDate,
      toDate: event.toDate,
    );
    result.fold(
      (failure) => emit(HomeworkError(failure.message)),
      (homeworkList) => emit(HomeworkLoaded(homeworkList)),
    );
  }
}
