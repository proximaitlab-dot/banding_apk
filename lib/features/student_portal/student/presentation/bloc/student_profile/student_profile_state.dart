import 'package:equatable/equatable.dart';
import '../../../domain/entities/student_profile.dart';

abstract class StudentProfileState extends Equatable {
  const StudentProfileState();

  @override
  List<Object> get props => [];
}

class StudentProfileInitial extends StudentProfileState {}

class StudentProfileLoading extends StudentProfileState {}

class StudentProfileLoaded extends StudentProfileState {
  final StudentProfile profile;

  const StudentProfileLoaded({required this.profile});

  @override
  List<Object> get props => [profile];
}

class StudentProfileError extends StudentProfileState {
  final String message;

  const StudentProfileError({required this.message});

  @override
  List<Object> get props => [message];
}
