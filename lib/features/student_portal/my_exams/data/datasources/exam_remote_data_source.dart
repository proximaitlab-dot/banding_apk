import 'package:dio/dio.dart';
import '../../../../../core/error/exceptions.dart';
import '../../../../auth/data/datasources/auth_local_data_source.dart';
import '../models/exam_model.dart';

abstract class ExamRemoteDataSource {
  Future<List<ExamModel>> getMyExams();
}

class ExamRemoteDataSourceImpl implements ExamRemoteDataSource {
  final Dio dio;
  final AuthLocalDataSource authLocalDataSource;

  ExamRemoteDataSourceImpl({
    required this.dio,
    required this.authLocalDataSource,
  });

  @override
  Future<List<ExamModel>> getMyExams() async {
    try {
      final token = await authLocalDataSource.getLastToken();
      final response = await dio.get(
        'v1/student/my-exams',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        List<dynamic>? list;
        if (data is Map && data['exams'] is List) {
          list = data['exams'] as List<dynamic>;
        } else if (data is Map && data['data'] is List) {
          list = data['data'] as List<dynamic>;
        } else if (data is List) {
          list = data;
        }
        if (list != null) {
          return list
              .map((e) => ExamModel.fromJson(Map<String, dynamic>.from(e)))
              .toList();
        }
        return [];
      }
      throw ServerException(message: response.statusMessage ?? 'Server Error');
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data is Map
            ? (e.response?.data['message'] ?? e.message ?? 'Server Error')
            : (e.message ?? 'Server Error'),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}
