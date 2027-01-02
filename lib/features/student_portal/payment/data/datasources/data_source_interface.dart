import '../models/payment_model.dart';

abstract class PaymentRemoteDataSource {
  Future<List<PaymentModel>> getPaymentHistory();

  /// bKash পেমেন্টের প্রমাণ (Sender No + TrxID) জমা দেয়।
  Future<String> submitFeePayment({
    required dynamic feeId,
    required String senderNumber,
    required String transactionId,
    String paymentMethod,
  });

  /// institute-এর পেমেন্ট তথ্য (bKash নম্বর + charge %)।
  Future<(String, double)> getPaymentConfig();
}
