import 'package:dartz/dartz.dart';
import '../../../../../core/error/failures.dart';
import '../entities/record_class_item.dart';

abstract class RecordClassRepository {
  Future<Either<Failure, List<RecordClassItem>>> getRecordClasses();
}
