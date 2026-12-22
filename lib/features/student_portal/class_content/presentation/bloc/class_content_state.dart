import 'package:equatable/equatable.dart';
import '../../domain/entities/class_content_item.dart';

abstract class ClassContentState extends Equatable {
  const ClassContentState();

  @override
  List<Object> get props => [];
}

class ClassContentInitial extends ClassContentState {}

class ClassContentLoading extends ClassContentState {}

class ClassContentLoaded extends ClassContentState {
  final List<ClassContentItem> contents;

  const ClassContentLoaded({required this.contents});

  @override
  List<Object> get props => [contents];
}

class ClassContentError extends ClassContentState {
  final String message;

  const ClassContentError({required this.message});

  @override
  List<Object> get props => [message];
}
