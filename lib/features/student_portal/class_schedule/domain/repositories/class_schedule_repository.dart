import 'package:dartz/dartz.dart';
import '../../../../../core/error/failures.dart';
import '../entities/class_schedule.dart';

abstract class ClassScheduleRepository {
  Future<Either<Failure, List<ClassSchedule>>> getClassSchedules();
}
