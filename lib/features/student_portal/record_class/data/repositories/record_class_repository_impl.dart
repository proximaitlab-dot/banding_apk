import 'package:dartz/dartz.dart';
import '../../../../../core/error/failures.dart';
import '../../../../../core/error/exceptions.dart';
import '../../domain/entities/record_class_item.dart';
import '../../domain/repositories/record_class_repository.dart';
import '../datasources/record_class_remote_data_source.dart';

class RecordClassRepositoryImpl implements RecordClassRepository {
  final RecordClassRemoteDataSource remoteDataSource;

  RecordClassRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<RecordClassItem>>> getRecordClasses() async {
    try {
      final result = await remoteDataSource.getRecordClasses();
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server Error'));
    }
  }
}
