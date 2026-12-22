import 'package:equatable/equatable.dart';
import '../../domain/entities/class_schedule.dart';

abstract class ClassScheduleState extends Equatable {
  const ClassScheduleState();

  @override
  List<Object> get props => [];
}

class ClassScheduleInitial extends ClassScheduleState {}

class ClassScheduleLoading extends ClassScheduleState {}

class ClassScheduleLoaded extends ClassScheduleState {
  final List<ClassSchedule> schedules;

  const ClassScheduleLoaded({required this.schedules});

  @override
  List<Object> get props => [schedules];
}

class ClassScheduleError extends ClassScheduleState {
  final String message;

  const ClassScheduleError({required this.message});

  @override
  List<Object> get props => [message];
}
