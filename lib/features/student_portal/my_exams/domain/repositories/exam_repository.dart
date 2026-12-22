import 'package:dartz/dartz.dart';
import '../../../../../core/error/failures.dart';
import '../entities/exam_item.dart';

abstract class ExamRepository {
  Future<Either<Failure, List<ExamItem>>> getMyExams();
}
