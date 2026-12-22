import 'package:dartz/dartz.dart';
import '../../../../../core/error/failures.dart';
import '../../../../../core/usecases/usecase.dart';
import '../entities/live_class_item.dart';
import '../repositories/live_class_repository.dart';

class GetLiveClasses implements UseCase<List<LiveClassItem>, NoParams> {
  final LiveClassRepository repository;

  GetLiveClasses(this.repository);

  @override
  Future<Either<Failure, List<LiveClassItem>>> call(NoParams params) async {
    return await repository.getLiveClasses();
  }
}
