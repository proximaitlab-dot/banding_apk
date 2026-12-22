import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/usecases/usecase.dart';
import '../../domain/usecases/get_live_classes.dart';
import 'live_class_event.dart';
import 'live_class_state.dart';

class LiveClassBloc extends Bloc<LiveClassEvent, LiveClassState> {
  final GetLiveClasses getLiveClasses;

  LiveClassBloc({required this.getLiveClasses}) : super(LiveClassInitial()) {
    on<LoadLiveClasses>(_onLoad);
  }

  Future<void> _onLoad(
    LoadLiveClasses event,
    Emitter<LiveClassState> emit,
  ) async {
    emit(LiveClassLoading());
    final result = await getLiveClasses(NoParams());
    result.fold(
      (failure) => emit(LiveClassError(message: failure.message)),
      (classes) => emit(LiveClassLoaded(classes: classes)),
    );
  }
}
