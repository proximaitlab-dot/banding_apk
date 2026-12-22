import 'package:dartz/dartz.dart';
import '../../../../../core/error/failures.dart';
import '../entities/live_class_item.dart';

abstract class LiveClassRepository {
  Future<Either<Failure, List<LiveClassItem>>> getLiveClasses();
}
