import 'package:equatable/equatable.dart';

abstract class ClassContentEvent extends Equatable {
  const ClassContentEvent();

  @override
  List<Object> get props => [];
}

class LoadClassContents extends ClassContentEvent {}
