import 'package:dartz/dartz.dart';
import '../../../../../core/error/failures.dart';
import '../../../../../core/usecases/usecase.dart';
import '../entities/record_class_item.dart';
import '../repositories/record_class_repository.dart';

class GetRecordClasses implements UseCase<List<RecordClassItem>, NoParams> {
  final RecordClassRepository repository;

  GetRecordClasses(this.repository);

  @override
  Future<Either<Failure, List<RecordClassItem>>> call(NoParams params) async {
    return await repository.getRecordClasses();
  }
}
