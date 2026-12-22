import 'package:equatable/equatable.dart';

abstract class ResultEvent extends Equatable {
  const ResultEvent();

  @override
  List<Object?> get props => [];
}

class GetResultHistoryEvent extends ResultEvent {
  final int? month;
  final int? year;

  const GetResultHistoryEvent({this.month, this.year});

  @override
  List<Object?> get props => [month, year];
}
