import 'package:dartz/dartz.dart';
import '../../../../../core/error/failures.dart';
import '../entities/payment.dart';
import '../repositories/payment_repository.dart';

class GetPaymentHistory {
  final PaymentRepository repository;

  GetPaymentHistory(this.repository);

  Future<Either<Failure, List<Payment>>> call() async {
    return await repository.getPaymentHistory();
  }
}
