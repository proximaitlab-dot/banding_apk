import '../../domain/entities/payment.dart';

class PaymentModel extends Payment {
  const PaymentModel({
    required super.id,
    required super.transactionId,
    required super.amount,
    required super.paymentMethod,
    required super.category,
    required super.date,
    required super.status,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: json['id'] ?? 0,
      transactionId: json['transection_id']?.toString() ?? '',
      amount: json['amount']?.toString() ?? '0',
      paymentMethod: json['payment_method'] ?? 'Unknown',
      category: json['transection_category'] ?? '',
      date: json['payment_date'] ?? '',
      status: json['transection_status'] ?? 'Unknown',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'transection_id': transactionId,
      'amount': amount,
      'payment_method': paymentMethod,
      'transection_category': category,
      'payment_date': date,
      'transection_status': status,
    };
  }
}
