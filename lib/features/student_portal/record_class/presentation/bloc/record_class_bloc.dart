import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/usecases/usecase.dart';
import '../../domain/usecases/get_record_classes.dart';
import 'record_class_event.dart';
import 'record_class_state.dart';

class RecordClassBloc extends Bloc<RecordClassEvent, RecordClassState> {
  final GetRecordClasses getRecordClasses;

  RecordClassBloc({required this.getRecordClasses})
    : super(RecordClassInitial()) {
    on<LoadRecordClasses>(_onLoad);
  }

  Future<void> _onLoad(
    LoadRecordClasses event,
    Emitter<RecordClassState> emit,
  ) async {
    emit(RecordClassLoading());
    final result = await getRecordClasses(NoParams());
    result.fold(
      (failure) => emit(RecordClassError(message: failure.message)),
      (classes) => emit(RecordClassLoaded(classes: classes)),
    );
  }
}
