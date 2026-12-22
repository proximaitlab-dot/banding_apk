import 'package:dartz/dartz.dart';
import '../../../../../core/error/exceptions.dart';
import '../../../../../core/error/failures.dart';
import '../../domain/entities/result.dart';
import '../../domain/repositories/result_repository.dart';
import '../datasources/result_remote_data_source.dart';

class ResultRepositoryImpl implements ResultRepository {
  final ResultRemoteDataSource remoteDataSource;

  ResultRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<Result>>> getResultHistory({
    int? month,
    int? year,
  }) async {
    try {
      final remoteResults = await remoteDataSource.getResultHistory(
        month: month,
        year: year,
      );
      return Right(remoteResults);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}
