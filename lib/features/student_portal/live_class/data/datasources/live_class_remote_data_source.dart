import 'package:dio/dio.dart';
import '../../../../../core/error/exceptions.dart';
import '../../../../auth/data/datasources/auth_local_data_source.dart';
import '../models/live_class_model.dart';

abstract class LiveClassRemoteDataSource {
  Future<List<LiveClassModel>> getLiveClasses();
}

class LiveClassRemoteDataSourceImpl implements LiveClassRemoteDataSource {
  final Dio dio;
  final AuthLocalDataSource authLocalDataSource;

  LiveClassRemoteDataSourceImpl({
    required this.dio,
    required this.authLocalDataSource,
  });

  @override
  Future<List<LiveClassModel>> getLiveClasses() async {
    try {
      final token = await authLocalDataSource.getLastToken();
      final response = await dio.get(
        'v1/student/live-classes',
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
        if (data is Map && data['liveClasses'] is List) {
          list = data['liveClasses'] as List<dynamic>;
        } else if (data is Map && data['data'] is List) {
          list = data['data'] as List<dynamic>;
        } else if (data is List) {
          list = data;
        }
        if (list != null) {
          return list
              .map((e) => LiveClassModel.fromJson(Map<String, dynamic>.from(e)))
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
