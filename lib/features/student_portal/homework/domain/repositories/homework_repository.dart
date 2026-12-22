import 'package:dartz/dartz.dart';
import '../../../../../core/error/failures.dart';
import '../entities/homework.dart';

abstract class HomeworkRepository {
  Future<Either<Failure, List<Homework>>> getHomeworkHistory({
    int? page,
    DateTime? fromDate,
    DateTime? toDate,
  });
}
