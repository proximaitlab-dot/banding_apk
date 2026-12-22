import 'package:equatable/equatable.dart';
import '../../domain/entities/user.dart';

enum LoginStatus { initial, loading, success, failure }

class LoginState extends Equatable {
  final LoginStatus status;
  final User? user;
  final String message;
  final bool isPasswordVisible;
  final bool rememberMe;
  final String? savedEmail;
  final String? savedPassword;

  const LoginState({
    this.status = LoginStatus.initial,
    this.user,
    this.message = '',
    this.isPasswordVisible = false,
    this.rememberMe = false,
    this.savedEmail,
    this.savedPassword,
  });

  LoginState copyWith({
    LoginStatus? status,
    User? user,
    String? message,
    bool? isPasswordVisible,
    bool? rememberMe,
    String? savedEmail,
    String? savedPassword,
  }) {
    return LoginState(
      status: status ?? this.status,
      user: user ?? this.user,
      message: message ?? this.message,
      isPasswordVisible: isPasswordVisible ?? this.isPasswordVisible,
      rememberMe: rememberMe ?? this.rememberMe,
      savedEmail: savedEmail ?? this.savedEmail,
      savedPassword: savedPassword ?? this.savedPassword,
    );
  }

  @override
  List<Object?> get props => [
    status,
    user,
    message,
    isPasswordVisible,
    rememberMe,
    savedEmail,
    savedPassword,
  ];
}
