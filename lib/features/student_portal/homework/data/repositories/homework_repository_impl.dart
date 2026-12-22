import 'package:dartz/dartz.dart';
import '../../../../../core/error/exceptions.dart';
import '../../../../../core/error/failures.dart';
import '../../domain/entities/homework.dart';
import '../../domain/repositories/homework_repository.dart';
import '../datasources/homework_remote_data_source.dart';

class HomeworkRepositoryImpl implements HomeworkRepository {
  final HomeworkRemoteDataSource remoteDataSource;

  HomeworkRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<Homework>>> getHomeworkHistory({
    int? page,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    try {
      final remoteHomework = await remoteDataSource.getHomeworkHistory(
        page: page,
        fromDate: fromDate,
        toDate: toDate,
      );
      return Right(remoteHomework);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}
