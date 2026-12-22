import 'package:equatable/equatable.dart';

abstract class ClassScheduleEvent extends Equatable {
  const ClassScheduleEvent();

  @override
  List<Object> get props => [];
}

class GetClassSchedulesEvent extends ClassScheduleEvent {}
