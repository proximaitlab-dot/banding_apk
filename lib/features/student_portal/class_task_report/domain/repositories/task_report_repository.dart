import 'package:dartz/dartz.dart';
import '../../../../../core/error/failures.dart';
import '../entities/task_report.dart';

abstract class TaskReportRepository {
  Future<Either<Failure, TaskReport>> getStudentTaskReport({
    required int month,
    required int year,
    int? studentId, // যদি আইডি না পাঠানো হয় তবে লগইন করা স্টুডেন্টের ডাটা আসবে
  });
}
