import 'package:dartz/dartz.dart';
import '../../../../../core/error/failures.dart';
import '../../../../../core/error/exceptions.dart';
import '../../domain/entities/task_report.dart';
import '../../domain/repositories/task_report_repository.dart';
import '../datasources/task_report_remote_data_source.dart';

class TaskReportRepositoryImpl implements TaskReportRepository {
  final TaskReportRemoteDataSource remoteDataSource;

  TaskReportRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, TaskReport>> getStudentTaskReport({
    required int month,
    required int year,
    int? studentId,
  }) async {
    try {
      final remoteReport = await remoteDataSource.getTaskReport(
        month: month,
        year: year,
        studentId: studentId,
      );
      return Right(remoteReport);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}
