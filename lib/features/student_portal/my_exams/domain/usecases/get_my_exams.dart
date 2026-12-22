import 'package:dartz/dartz.dart';
import '../../../../../core/error/failures.dart';
import '../../../../../core/usecases/usecase.dart';
import '../entities/exam_item.dart';
import '../repositories/exam_repository.dart';

class GetMyExams implements UseCase<List<ExamItem>, NoParams> {
  final ExamRepository repository;

  GetMyExams(this.repository);

  @override
  Future<Either<Failure, List<ExamItem>>> call(NoParams params) async {
    return await repository.getMyExams();
  }
}
