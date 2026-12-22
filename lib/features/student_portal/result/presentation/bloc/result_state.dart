import 'package:equatable/equatable.dart';
import '../../domain/entities/result.dart';

abstract class ResultState extends Equatable {
  const ResultState();

  @override
  List<Object?> get props => [];
}

class ResultInitial extends ResultState {}

class ResultLoading extends ResultState {}

class ResultLoaded extends ResultState {
  final List<Result> resultList;

  const ResultLoaded(this.resultList);

  @override
  List<Object?> get props => [resultList];
}

class ResultError extends ResultState {
  final String message;

  const ResultError(this.message);

  @override
  List<Object?> get props => [message];
}
