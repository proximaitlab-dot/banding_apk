import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/login_user.dart';
import 'login_event.dart';
import 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final LoginUser loginUser;
  final AuthRepository authRepository;

  LoginBloc(this.loginUser, this.authRepository) : super(const LoginState()) {
    on<LoginButtonPressed>(_onLoginPressed);
    on<LoginPasswordVisibilityToggled>(_onTogglePasswordVisibility);
    on<LoginRememberMeToggled>(_onToggleRememberMe);
    on<LoginLoadSavedCredentials>(_onLoadSavedCredentials);
  }

  Future<void> _onLoginPressed(
    LoginButtonPressed event,
    Emitter<LoginState> emit,
  ) async {
    emit(state.copyWith(status: LoginStatus.loading));
    final result = await loginUser(event.email, event.password);
    await result.fold(
      (failure) async {
        emit(
          state.copyWith(status: LoginStatus.failure, message: failure.message),
        );
      },
      (user) async {
        if (state.rememberMe) {
          await authRepository.saveCredentials(event.email, event.password);
        } else {
          await authRepository.clearCredentials();
        }

        emit(state.copyWith(status: LoginStatus.success, user: user));
      },
    );
  }

  void _onTogglePasswordVisibility(
    LoginPasswordVisibilityToggled event,
    Emitter<LoginState> emit,
  ) {
    emit(state.copyWith(isPasswordVisible: !state.isPasswordVisible));
  }

  void _onToggleRememberMe(
    LoginRememberMeToggled event,
    Emitter<LoginState> emit,
  ) {
    emit(state.copyWith(rememberMe: !state.rememberMe));
  }

  Future<void> _onLoadSavedCredentials(
    LoginLoadSavedCredentials event,
    Emitter<LoginState> emit,
  ) async {
    final credentials = await authRepository.getCredentials();
    if (credentials != null) {
      emit(
        state.copyWith(
          savedEmail: credentials['email'],
          savedPassword: credentials['password'],
          rememberMe: true,
        ),
      );
    }
  }
}
