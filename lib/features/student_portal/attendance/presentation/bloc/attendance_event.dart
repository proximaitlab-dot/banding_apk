import 'package:equatable/equatable.dart';

abstract class AttendanceEvent extends Equatable {
  const AttendanceEvent();

  @override
  List<Object> get props => [];
}

class GetAttendanceHistoryEvent extends AttendanceEvent {
  final int month;
  final int year;

  const GetAttendanceHistoryEvent({required this.month, required this.year});

  @override
  List<Object> get props => [month, year];
}
