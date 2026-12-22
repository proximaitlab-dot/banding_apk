import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/usecases/usecase.dart';
import '../../domain/usecases/get_my_exams.dart';
import 'exam_event.dart';
import 'exam_state.dart';

class ExamBloc extends Bloc<ExamEvent, ExamState> {
  final GetMyExams getMyExams;

  ExamBloc({required this.getMyExams}) : super(ExamInitial()) {
    on<LoadMyExams>(_onLoad);
  }

  Future<void> _onLoad(LoadMyExams event, Emitter<ExamState> emit) async {
    emit(ExamLoading());
    final result = await getMyExams(NoParams());
    result.fold(
      (failure) => emit(ExamError(message: failure.message)),
      (exams) => emit(ExamLoaded(exams: exams)),
    );
  }
}
