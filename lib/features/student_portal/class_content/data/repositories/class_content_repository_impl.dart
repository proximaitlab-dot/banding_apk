import 'package:dartz/dartz.dart';
import '../../../../../core/error/failures.dart';
import '../../../../../core/error/exceptions.dart';
import '../../domain/entities/class_content_item.dart';
import '../../domain/repositories/class_content_repository.dart';
import '../datasources/class_content_remote_data_source.dart';

class ClassContentRepositoryImpl implements ClassContentRepository {
  final ClassContentRemoteDataSource remoteDataSource;

  ClassContentRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<ClassContentItem>>> getClassContents() async {
    try {
      final result = await remoteDataSource.getClassContents();
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server Error'));
    }
  }
}
