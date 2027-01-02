import 'package:dio/dio.dart';
import '../../../../../core/error/exceptions.dart';
import '../../../../auth/data/datasources/auth_local_data_source.dart';
import 'data_source_interface.dart';
import '../models/payment_model.dart';

class PaymentRemoteDataSourceImpl implements PaymentRemoteDataSource {
  final Dio dio;
  final AuthLocalDataSource authLocalDataSource;

  PaymentRemoteDataSourceImpl({
    required this.dio,
    required this.authLocalDataSource,
  });

  @override
  Future<List<PaymentModel>> getPaymentHistory() async {
    try {
      final token = await authLocalDataSource.getLastToken();
      final response = await dio.get(
        'v1/student/fee-history',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        if (response.data != null && response.data is Map) {
          final data = response.data;
          if (data.containsKey('payments')) {
            final List<dynamic> list = data['payments'];
            return list.map((e) => PaymentModel.fromJson(e)).toList();
          }
        }
        return [];
      } else {
        throw ServerException(
          message: response.statusMessage ?? 'Server Error',
        );
      }
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data['message'] ?? e.message ?? 'Server Error',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<String> submitFeePayment({
    required dynamic feeId,
    required String senderNumber,
    required String transactionId,
    String paymentMethod = 'bKash',
  }) async {
    try {
      final token = await authLocalDataSource.getLastToken();
      final response = await dio.post(
        'v1/student/fee-payment',
        data: {
          'fee_id': feeId,
          'sender_number': senderNumber,
          'transaction_id': transactionId,
          'payment_method': paymentMethod,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );
      final data = response.data;
      if (response.statusCode == 200 &&
          data is Map &&
          (data['success'] == true)) {
        return (data['message'] ?? 'Payment submitted').toString();
      }
      throw ServerException(
        message: (data is Map ? data['message'] : null) ?? 'Submission failed',
      );
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data is Map
            ? (e.response?.data['message'] ?? 'Submission failed')
            : (e.message ?? 'Submission failed'),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<(String, double)> getPaymentConfig() async {
    try {
      final token = await authLocalDataSource.getLastToken();
      final response = await dio.get(
        'v1/student/payment-config',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );
      final data = response.data;
      if (response.statusCode == 200 && data is Map) {
        final number = (data['bkash_number'] ?? '').toString();
        final charge =
            double.tryParse((data['charge_percent'] ?? '1.5').toString()) ?? 1.5;
        return (number, charge);
      }
      return ('', 1.5);
    } catch (_) {
      return ('', 1.5);
    }
  }
}
