import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/usecases/usecase.dart';
import '../../domain/usecases/get_notifications.dart';
import 'notification_event.dart';
import 'notification_state.dart';

class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  final GetNotifications getNotifications;

  NotificationBloc({required this.getNotifications})
      : super(NotificationInitial()) {
    on<LoadNotifications>(_onLoad);
  }

  Future<void> _onLoad(
      LoadNotifications event, Emitter<NotificationState> emit) async {
    emit(NotificationLoading());
    final result = await getNotifications(NoParams());
    result.fold(
      (failure) => emit(NotificationError(message: failure.message)),
      (items) => emit(NotificationLoaded(items: items)),
    );
  }
}
