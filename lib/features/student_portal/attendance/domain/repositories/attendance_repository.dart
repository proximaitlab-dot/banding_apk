import 'package:dartz/dartz.dart';
import '../../../../../core/error/failures.dart';
import '../entities/attendance.dart';

abstract class AttendanceRepository {
  Future<Either<Failure, List<Attendance>>> getAttendanceHistory({
    required int month,
    required int year,
  });
}
