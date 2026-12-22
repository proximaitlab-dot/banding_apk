import 'package:equatable/equatable.dart';
import '../../domain/entities/live_class_item.dart';

abstract class LiveClassState extends Equatable {
  const LiveClassState();

  @override
  List<Object> get props => [];
}

class LiveClassInitial extends LiveClassState {}

class LiveClassLoading extends LiveClassState {}

class LiveClassLoaded extends LiveClassState {
  final List<LiveClassItem> classes;

  const LiveClassLoaded({required this.classes});

  @override
  List<Object> get props => [classes];
}

class LiveClassError extends LiveClassState {
  final String message;

  const LiveClassError({required this.message});

  @override
  List<Object> get props => [message];
}
