import 'package:equatable/equatable.dart';
import '../../domain/entities/record_class_item.dart';

abstract class RecordClassState extends Equatable {
  const RecordClassState();

  @override
  List<Object> get props => [];
}

class RecordClassInitial extends RecordClassState {}

class RecordClassLoading extends RecordClassState {}

class RecordClassLoaded extends RecordClassState {
  final List<RecordClassItem> classes;

  const RecordClassLoaded({required this.classes});

  @override
  List<Object> get props => [classes];
}

class RecordClassError extends RecordClassState {
  final String message;

  const RecordClassError({required this.message});

  @override
  List<Object> get props => [message];
}
