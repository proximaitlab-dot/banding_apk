import 'package:dartz/dartz.dart';
import '../../../../../core/error/failures.dart';
import '../../../../../core/error/exceptions.dart';
import '../../domain/entities/class_schedule.dart';
import '../../domain/repositories/class_schedule_repository.dart';
import '../datasources/class_schedule_remote_data_source.dart';

class ClassScheduleRepositoryImpl implements ClassScheduleRepository {
  final ClassScheduleRemoteDataSource remoteDataSource;

  ClassScheduleRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<ClassSchedule>>> getClassSchedules() async {
    try {
      final remoteClassSchedules = await remoteDataSource.getClassSchedules();
      return Right(remoteClassSchedules);
    } on ServerException {
      return Left(const ServerFailure('Server Error'));
    }
  }
}
