import 'package:dio/dio.dart';
import '../../../../../core/error/exceptions.dart';
import '../../../../auth/data/datasources/auth_local_data_source.dart';
import '../models/result_model.dart';

abstract class ResultRemoteDataSource {
  Future<List<ResultModel>> getResultHistory({int? month, int? year});
}

class ResultRemoteDataSourceImpl implements ResultRemoteDataSource {
  final Dio dioClient;
  final AuthLocalDataSource authLocalDataSource;

  ResultRemoteDataSourceImpl({
    required this.dioClient,
    required this.authLocalDataSource,
  });

  @override
  Future<List<ResultModel>> getResultHistory({int? month, int? year}) async {
    try {
      final token = await authLocalDataSource.getLastToken();
      final Map<String, dynamic> queryParams = {};
      if (month != null) queryParams['month'] = month;
      if (year != null) queryParams['year'] = year;

      final response = await dioClient.get(
        'v1/student/result-history',
        queryParameters: queryParams,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );

      // Response structure verification based on user input
      if (response.statusCode == 200) {
        final data = response.data;
        final resultsList = _extractResultsList(data);
        return resultsList
            .where((e) => e is Map)
            .map((e) => ResultModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      } else {
        throw ServerException(message: 'Failed to fetch results');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.message ?? 'Unknown error occurred');
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  List<dynamic> _extractResultsList(dynamic data) {
    if (data is List) {
      return data;
    }

    if (data is! Map<String, dynamic>) {
      return const [];
    }

    // Common shapes:
    // 1) { results: { data: [...] } }
    // 2) { results: [...] }
    // 3) { data: [...] }
    final results = data['results'];
    if (results is Map<String, dynamic> && results['data'] is List) {
      return results['data'] as List<dynamic>;
    }
    if (results is List) {
      return results;
    }

    final directData = data['data'];
    if (directData is List) {
      return directData;
    }

    return const [];
  }
}
