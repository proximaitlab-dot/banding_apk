import 'package:equatable/equatable.dart';
import '../../domain/entities/student_dashboard_data.dart';

abstract class StudentDashboardEvent extends Equatable {
  const StudentDashboardEvent();

  @override
  List<Object> get props => [];
}

class LoadStudentDashboardData extends StudentDashboardEvent {}

abstract class StudentDashboardState extends Equatable {
  const StudentDashboardState();

  @override
  List<Object> get props => [];
}

class StudentDashboardInitial extends StudentDashboardState {}

class StudentDashboardLoading extends StudentDashboardState {}

class StudentDashboardSuccess extends StudentDashboardState {
  final StudentDashboardData data;

  const StudentDashboardSuccess(this.data);

  @override
  List<Object> get props => [data];
}

class StudentDashboardFailure extends StudentDashboardState {
  final String message;

  const StudentDashboardFailure(this.message);

  @override
  List<Object> get props => [message];
}
