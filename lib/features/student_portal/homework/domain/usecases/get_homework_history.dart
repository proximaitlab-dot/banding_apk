import 'package:dartz/dartz.dart';
import '../../../../../core/error/failures.dart';
import '../entities/homework.dart';
import '../repositories/homework_repository.dart';

class GetHomeworkHistory {
  final HomeworkRepository repository;

  GetHomeworkHistory(this.repository);

  Future<Either<Failure, List<Homework>>> call({
    int? page,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    return await repository.getHomeworkHistory(
      page: page,
      fromDate: fromDate,
      toDate: toDate,
    );
  }
}
