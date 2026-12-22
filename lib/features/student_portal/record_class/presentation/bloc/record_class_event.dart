import 'package:equatable/equatable.dart';

abstract class RecordClassEvent extends Equatable {
  const RecordClassEvent();

  @override
  List<Object> get props => [];
}

class LoadRecordClasses extends RecordClassEvent {}
