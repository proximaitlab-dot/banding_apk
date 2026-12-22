import 'package:dartz/dartz.dart';
import '../../../../../core/error/exceptions.dart';
import '../../../../../core/error/failures.dart';
import '../datasources/data_source_interface.dart';
import '../../domain/entities/payment.dart';
import '../../domain/repositories/payment_repository.dart';

class PaymentRepositoryImpl implements PaymentRepository {
  final PaymentRemoteDataSource remoteDataSource;

  PaymentRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<Payment>>> getPaymentHistory() async {
    try {
      final remotePayment = await remoteDataSource.getPaymentHistory();
      return Right(remotePayment);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}
