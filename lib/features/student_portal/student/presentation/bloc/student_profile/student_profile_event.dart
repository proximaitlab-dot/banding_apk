import 'package:equatable/equatable.dart';

abstract class StudentProfileEvent extends Equatable {
  const StudentProfileEvent();

  @override
  List<Object> get props => [];
}

class GetStudentProfileEvent extends StudentProfileEvent {}

class UpdateStudentProfileEvent extends StudentProfileEvent {
  final Map<String, dynamic> payload;

  const UpdateStudentProfileEvent({required this.payload});

  @override
  List<Object> get props => [payload];
}
