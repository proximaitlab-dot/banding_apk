import 'package:dio/dio.dart';
import '../../../../../core/error/exceptions.dart';
import '../../../../auth/data/datasources/auth_local_data_source.dart';
import '../models/attendance_model.dart';

abstract class AttendanceRemoteDataSource {
  Future<List<AttendanceModel>> getAttendanceHistory({
    required int month,
    required int year,
  });
}

class AttendanceRemoteDataSourceImpl implements AttendanceRemoteDataSource {
  final Dio dio;
  final AuthLocalDataSource authLocalDataSource;

  AttendanceRemoteDataSourceImpl({
    required this.dio,
    required this.authLocalDataSource,
  });

  @override
  Future<List<AttendanceModel>> getAttendanceHistory({
    required int month,
    required int year,
  }) async {
    try {
      final token = await authLocalDataSource.getLastToken();
      final response = await dio.get(
        'v1/student/attendance-history',
        queryParameters: {'month': month, 'year': year},
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );

      // print("Attendance Response: ${response.data}"); // Debugging

      if (response.statusCode == 200) {
        if (response.data != null) {
          final data = response.data;

          if (data is Map && data.containsKey('attendanceRecords')) {
            final List<dynamic> list = data['attendanceRecords'];
            return list.map((e) => AttendanceModel.fromJson(e)).toList();
          } else if (data is Map && data.containsKey('data')) {
            final List<dynamic> list = data['data'];
            return list.map((e) => AttendanceModel.fromJson(e)).toList();
          } else if (data is List) {
            return data.map((e) => AttendanceModel.fromJson(e)).toList();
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
}
