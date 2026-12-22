import 'package:equatable/equatable.dart';

class Payment extends Equatable {
  final int id;
  final String transactionId;
  final String amount;
  final String paymentMethod;
  final String category;
  final String date;
  final String status;

  const Payment({
    required this.id,
    required this.transactionId,
    required this.amount,
    required this.paymentMethod,
    required this.category,
    required this.date,
    required this.status,
  });

  @override
  List<Object?> get props => [
    id,
    transactionId,
    amount,
    paymentMethod,
    category,
    date,
    status,
  ];
}
