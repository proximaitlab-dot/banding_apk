import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/usecases/usecase.dart';
import '../../domain/usecases/get_class_contents.dart';
import 'class_content_event.dart';
import 'class_content_state.dart';

class ClassContentBloc extends Bloc<ClassContentEvent, ClassContentState> {
  final GetClassContents getClassContents;

  ClassContentBloc({required this.getClassContents})
    : super(ClassContentInitial()) {
    on<LoadClassContents>(_onLoad);
  }

  Future<void> _onLoad(
    LoadClassContents event,
    Emitter<ClassContentState> emit,
  ) async {
    emit(ClassContentLoading());
    final result = await getClassContents(NoParams());
    result.fold(
      (failure) => emit(ClassContentError(message: failure.message)),
      (contents) => emit(ClassContentLoaded(contents: contents)),
    );
  }
}
