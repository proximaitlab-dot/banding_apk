import 'package:dartz/dartz.dart';
import '../../../../../core/error/failures.dart';
import '../../../../../core/usecases/usecase.dart';
import '../entities/class_schedule.dart';
import '../repositories/class_schedule_repository.dart';

class GetClassSchedules implements UseCase<List<ClassSchedule>, NoParams> {
  final ClassScheduleRepository repository;

  GetClassSchedules(this.repository);

  @override
  Future<Either<Failure, List<ClassSchedule>>> call(NoParams params) async {
    return await repository.getClassSchedules();
  }
}
