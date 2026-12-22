import 'package:dartz/dartz.dart';
import '../../../../../core/error/failures.dart';
import '../entities/result.dart';
import '../repositories/result_repository.dart';

class GetResultHistory {
  final ResultRepository repository;

  GetResultHistory(this.repository);

  Future<Either<Failure, List<Result>>> call({int? month, int? year}) async {
    return await repository.getResultHistory(month: month, year: year);
  }
}
