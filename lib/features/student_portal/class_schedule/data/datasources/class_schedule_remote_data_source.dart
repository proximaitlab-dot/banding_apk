import 'package:dio/dio.dart';
import '../../../../../core/error/exceptions.dart';
import '../../../../auth/data/datasources/auth_local_data_source.dart';
import '../models/class_schedule_model.dart';

abstract class ClassScheduleRemoteDataSource {
  Future<List<ClassScheduleModel>> getClassSchedules();
}

class ClassScheduleRemoteDataSourceImpl
    implements ClassScheduleRemoteDataSource {
  final Dio dio;
  final AuthLocalDataSource authLocalDataSource;

  ClassScheduleRemoteDataSourceImpl({
    required this.dio,
    required this.authLocalDataSource,
  });

  @override
  Future<List<ClassScheduleModel>> getClassSchedules() async {
    try {
      final token = await authLocalDataSource.getLastToken();
      final response = await dio.get(
        'v1/student/class-schedule',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );
      // print("Class Schedule Response: ${response.data}"); // Debug log

      if (response.statusCode == 200) {
        if (response.data != null && response.data is Map) {
          final data = response.data;
          if (data.containsKey('schedules')) {
            final schedulesData = data['schedules'];

            if (schedulesData is List) {
              if (schedulesData.isEmpty) {
                return [];
              }
              // If it's a non-empty list, it might be a different structure,
              // but for now we assume it's just the empty case/error case if not Map.
              // We'll log or return empty if we can't parse.
              return [];
            }

            if (schedulesData is Map<String, dynamic>) {
              final List<ClassScheduleModel> allSchedules = [];
              schedulesData.forEach((day, schedulesList) {
                if (schedulesList is List) {
                  for (var scheduleJson in schedulesList) {
                    allSchedules.add(ClassScheduleModel.fromJson(scheduleJson));
                  }
                }
              });
              return allSchedules;
            }

            return [];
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
