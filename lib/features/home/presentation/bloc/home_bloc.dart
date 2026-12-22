import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_current_user.dart';
import 'home_event.dart';
import 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final GetCurrentUser getCurrentUser;

  HomeBloc(this.getCurrentUser) : super(HomeInitial()) {
    on<LoadHomeData>((event, emit) async {
      emit(HomeLoading());
      try {
        final user = await getCurrentUser();
        if (user != null) {
          emit(HomeLoaded(user));
        } else {
          emit(const HomeError('User not logged in'));
        }
      } catch (e) {
        emit(HomeError(e.toString()));
      }
    });
  }
}
