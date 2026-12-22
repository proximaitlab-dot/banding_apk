import 'package:dartz/dartz.dart';
import '../../../../../core/error/failures.dart';
import '../../../../../core/usecases/usecase.dart';
import '../entities/class_content_item.dart';
import '../repositories/class_content_repository.dart';

class GetClassContents implements UseCase<List<ClassContentItem>, NoParams> {
  final ClassContentRepository repository;

  GetClassContents(this.repository);

  @override
  Future<Either<Failure, List<ClassContentItem>>> call(NoParams params) async {
    return await repository.getClassContents();
  }
}
