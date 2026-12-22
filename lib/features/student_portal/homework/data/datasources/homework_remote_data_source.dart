import 'package:dio/dio.dart';
import '../../../../../core/error/exceptions.dart';
import '../../../../auth/data/datasources/auth_local_data_source.dart';
import '../models/homework_model.dart';

abstract class HomeworkRemoteDataSource {
  Future<List<HomeworkModel>> getHomeworkHistory({
    int? page,
    DateTime? fromDate,
    DateTime? toDate,
  });
}

class HomeworkRemoteDataSourceImpl implements HomeworkRemoteDataSource {
  final Dio dioClient;
  final AuthLocalDataSource authLocalDataSource;

  HomeworkRemoteDataSourceImpl({
    required this.dioClient,
    required this.authLocalDataSource,
  });

  @override
  Future<List<HomeworkModel>> getHomeworkHistory({
    int? page,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    try {
      final token = await authLocalDataSource.getLastToken();
      final Map<String, dynamic> queryParams = {};
      if (page != null) queryParams['page'] = page;
      if (fromDate != null) {
        queryParams['from_date'] = _formatDate(fromDate);
      }
      if (toDate != null) {
        queryParams['to_date'] = _formatDate(toDate);
      }

      final response = await dioClient.get(
        'v1/student/homeworks-history',
        queryParameters: queryParams,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final list = _extractHomeworkList(data);
        return list
            .whereType<Map<String, dynamic>>()
            .map((e) => HomeworkModel.fromJson(e))
            .toList();
      } else {
        throw ServerException(message: 'Failed to fetch homework history');
      }
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data['message'] ?? e.message ?? 'Unknown error',
      );
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  List<dynamic> _extractHomeworkList(dynamic data) {
    if (data is List) {
      return data;
    }

    if (data is! Map<String, dynamic>) {
      return const [];
    }

    // Common shapes:
    // 1) { homeworks: { data: [...] } }
    // 2) { homeworks: [...] }
    // 3) { data: [...] }
    final homeworks = data['homeworks'];
    if (homeworks is Map<String, dynamic> && homeworks['data'] is List) {
      return homeworks['data'] as List<dynamic>;
    }
    if (homeworks is List) {
      return homeworks;
    }

    final directData = data['data'];
    if (directData is List) {
      return directData;
    }

    return const [];
  }
}
