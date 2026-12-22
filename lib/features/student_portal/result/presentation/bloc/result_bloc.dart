import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_result_history.dart';
import 'result_event.dart';
import 'result_state.dart';

class ResultBloc extends Bloc<ResultEvent, ResultState> {
  final GetResultHistory getResultHistory;

  ResultBloc({required this.getResultHistory}) : super(ResultInitial()) {
    on<GetResultHistoryEvent>(_onGetResultHistory);
  }

  Future<void> _onGetResultHistory(
    GetResultHistoryEvent event,
    Emitter<ResultState> emit,
  ) async {
    emit(ResultLoading());
    final result = await getResultHistory(month: event.month, year: event.year);
    result.fold(
      (failure) => emit(ResultError(failure.message)),
      (results) => emit(ResultLoaded(results)),
    );
  }
}
