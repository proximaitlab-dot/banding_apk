import 'package:equatable/equatable.dart';

abstract class LoginEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoginButtonPressed extends LoginEvent {
  final String email;
  final String password;
  LoginButtonPressed(this.email, this.password);
}

class LoginPasswordVisibilityToggled extends LoginEvent {}

class LoginRememberMeToggled extends LoginEvent {}

class LoginLoadSavedCredentials extends LoginEvent {}
