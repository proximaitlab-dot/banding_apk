import 'package:dartz/dartz.dart';
import '../../../../../core/error/failures.dart';
import '../entities/class_content_item.dart';

abstract class ClassContentRepository {
  Future<Either<Failure, List<ClassContentItem>>> getClassContents();
}
