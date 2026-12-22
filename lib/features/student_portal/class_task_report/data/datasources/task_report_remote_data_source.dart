import 'package:dio/dio.dart';
import '../../../../../core/error/exceptions.dart';
import '../../../../auth/data/datasources/auth_local_data_source.dart';
import '../models/task_report_model.dart';

abstract class TaskReportRemoteDataSource {
  Future<TaskReportModel> getTaskReport({
    required int month,
    required int year,
    int? studentId,
  });
}

class TaskReportRemoteDataSourceImpl implements TaskReportRemoteDataSource {
  final Dio dioClient;
  final AuthLocalDataSource authLocalDataSource;

  TaskReportRemoteDataSourceImpl({
    required this.dioClient,
    required this.authLocalDataSource,
  });

  @override
  Future<TaskReportModel> getTaskReport({
    required int month,
    required int year,
    int? studentId,
  }) async {
    try {
      final token = await authLocalDataSource.getLastToken();

      try {
        return await _fetchFromEndpoint(
          endpoint: 'v1/student/class-task-report',
          token: token,
          month: month,
          year: year,
          studentId: studentId,
        );
      } on DioException catch (e) {
        final statusCode = e.response?.statusCode;
        final message = _extractServerMessage(e.response?.data).toLowerCase();
        final shouldTryFallback =
            statusCode == 404 ||
            statusCode == 500 ||
            message == 'server error' ||
            message.contains('route') ||
            message.contains('not found');

        if (!shouldTryFallback) {
          rethrow;
        }

        return await _fetchFromEndpoint(
          endpoint: 'v1/student/task-report',
          token: token,
          month: month,
          year: year,
          studentId: studentId,
        );
      }
    } on DioException catch (e) {
      throw ServerException(message: _mapDioErrorToMessage(e));
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  Future<TaskReportModel> _fetchFromEndpoint({
    required String endpoint,
    required String token,
    required int month,
    required int year,
    int? studentId,
  }) async {
    final response = await dioClient.get(
      endpoint,
      queryParameters: {
        'month': month,
        'year': year,
        if (studentId != null) 'student_id': studentId,
      },
      options: Options(
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      ),
    );

    if (response.statusCode != 200) {
      throw ServerException(message: 'Failed to load report');
    }

    final body = response.data;
    if (body is Map<String, dynamic>) {
      final reportData = body['data'] ?? body['report'] ?? body;
      if (reportData is Map<String, dynamic>) {
        return TaskReportModel.fromJson(reportData);
      }
    }

    throw ServerException(message: 'Invalid class task report response');
  }

  String _extractServerMessage(dynamic data) {
    if (data is Map<String, dynamic> && data['message'] is String) {
      return data['message'] as String;
    }
    return '';
  }

  String _mapDioErrorToMessage(DioException e) {
    final statusCode = e.response?.statusCode;

    if (statusCode == 404) {
      return 'Class task report is not available yet. Please try again later.';
    }

    if (statusCode == 500) {
      return 'Class task report service is not ready yet. Please try again later.';
    }

    if (statusCode == 401 || statusCode == 403) {
      return 'Your session has expired. Please login again.';
    }

    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return 'Server is taking too long to respond. Please try again.';
    }

    if (e.type == DioExceptionType.connectionError) {
      return 'No internet connection. Please check your network.';
    }

    final data = e.response?.data;
    if (data is Map<String, dynamic> && data['message'] is String) {
      final message = (data['message'] as String).trim();
      if (message.toLowerCase() == 'server error') {
        return 'Class task report service is not ready yet. Please try again later.';
      }
      return message;
    }

    return 'Unable to load class task report right now.';
  }
}
