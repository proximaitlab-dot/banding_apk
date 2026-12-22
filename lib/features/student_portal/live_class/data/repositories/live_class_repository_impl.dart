import 'package:dartz/dartz.dart';
import '../../../../../core/error/failures.dart';
import '../../../../../core/error/exceptions.dart';
import '../../domain/entities/live_class_item.dart';
import '../../domain/repositories/live_class_repository.dart';
import '../datasources/live_class_remote_data_source.dart';

class LiveClassRepositoryImpl implements LiveClassRepository {
  final LiveClassRemoteDataSource remoteDataSource;

  LiveClassRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<LiveClassItem>>> getLiveClasses() async {
    try {
      final result = await remoteDataSource.getLiveClasses();
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server Error'));
    }
  }
}
