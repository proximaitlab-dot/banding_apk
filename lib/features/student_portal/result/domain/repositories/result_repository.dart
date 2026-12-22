import 'package:dartz/dartz.dart';
import '../../../../../core/error/failures.dart';
import '../entities/result.dart';

abstract class ResultRepository {
  Future<Either<Failure, List<Result>>> getResultHistory({
    int? month,
    int? year,
  });
}
