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

/// API রেসপন্স যেকোনো আকারে (List, nested Map, বা date/id দিয়ে keyed Map)
/// থাকলেও attendance record-এর List বের করে আনে।
List<dynamic> _extractRecords(dynamic d) {
  if (d is List) return d;
  if (d is Map) {
    for (final k in const [
      'attendanceRecords',
      'records',
      'attendances',
      'attendance',
      'data',
      'list',
      'items',
      'result',
    ]) {
      final v = d[k];
      if (v is List) return v;
      if (v is Map) {
        final r = _extractRecords(v);
        if (r.isNotEmpty) return r;
      }
    }
    // যেকোনো List-value যার আইটেম Map
    for (final v in d.values) {
      if (v is List && (v.isEmpty || v.first is Map)) return v;
    }
    // date/id দিয়ে keyed Map → শুধু Map-value গুলো নাও
    final vals = d.values.whereType<Map>().toList();
    if (vals.isNotEmpty) return vals;
  }
  return [];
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
          final list = _extractRecords(response.data);
          return list
              .whereType<Map>()
              .map((e) =>
                  AttendanceModel.fromJson(Map<String, dynamic>.from(e)))
              .toList();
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
