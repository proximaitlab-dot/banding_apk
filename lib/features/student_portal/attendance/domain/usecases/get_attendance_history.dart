import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../../core/error/failures.dart';
import '../../../../../core/usecases/usecase.dart';
import '../entities/attendance.dart';
import '../repositories/attendance_repository.dart';

class GetAttendanceHistory
    implements UseCase<List<Attendance>, AttendanceHistoryParams> {
  final AttendanceRepository repository;

  GetAttendanceHistory(this.repository);

  @override
  Future<Either<Failure, List<Attendance>>> call(
    AttendanceHistoryParams params,
  ) async {
    return await repository.getAttendanceHistory(
      month: params.month,
      year: params.year,
    );
  }
}

class AttendanceHistoryParams extends Equatable {
  final int month;
  final int year;

  const AttendanceHistoryParams({required this.month, required this.year});

  @override
  List<Object> get props => [month, year];
}
