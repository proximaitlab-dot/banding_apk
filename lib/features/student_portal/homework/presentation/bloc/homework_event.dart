import 'package:equatable/equatable.dart';

abstract class HomeworkEvent extends Equatable {
  const HomeworkEvent();

  @override
  List<Object> get props => [];
}

class GetHomeworkHistoryEvent extends HomeworkEvent {
  final int? page;
  final DateTime? fromDate;
  final DateTime? toDate;

  const GetHomeworkHistoryEvent({this.page, this.fromDate, this.toDate});

  @override
  List<Object> get props => [page ?? 1, fromDate ?? '', toDate ?? ''];
}
