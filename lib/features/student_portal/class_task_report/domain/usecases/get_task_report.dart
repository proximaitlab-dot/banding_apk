import 'package:dartz/dartz.dart';
import '../../../../../core/error/failures.dart';
import '../entities/task_report.dart';
import '../repositories/task_report_repository.dart';

class GetTaskReport {
  final TaskReportRepository repository;

  GetTaskReport(this.repository);

  Future<Either<Failure, TaskReport>> call({
    required int month,
    required int year,
    int? studentId,
  }) async {
    return await repository.getStudentTaskReport(
      month: month,
      year: year,
      studentId: studentId,
    );
  }
}
