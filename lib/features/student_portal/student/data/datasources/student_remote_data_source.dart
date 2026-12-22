import 'dart:io';

import 'package:dio/dio.dart';
import '../../../../../core/error/exceptions.dart';
import '../models/student_dashboard_model.dart';
import '../models/student_profile_model.dart';

abstract class StudentRemoteDataSource {
  Future<StudentDashboardModel> getDashboardData(String token);
  Future<StudentProfileModel> getStudentProfile(String token);
  Future<StudentProfileModel> updateStudentProfile(
    String token,
    Map<String, dynamic> payload,
  );
}

class StudentRemoteDataSourceImpl implements StudentRemoteDataSource {
  final Dio dio;

  StudentRemoteDataSourceImpl({required this.dio});

  @override
  Future<StudentDashboardModel> getDashboardData(String token) async {
    // Assuming the endpoint based on the request and existing patterns
    const url =
        'v1/student/dashboard'; // DioClient base URL is https://coachingsheba.com/api

    try {
      final response = await dio.get(
        url,
        options: Options(
          receiveTimeout: const Duration(seconds: 45),
          sendTimeout: const Duration(seconds: 30),
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        // The user provided structure is:
        // { "message": ..., "todayClasses": [], ... }
        // We assume this is the direct body or under 'data'?
        // Usually standard response.
        // Let's assume response.data is the JSON map.
        return StudentDashboardModel.fromJson(response.data);
      } else {
        throw ServerException(message: 'Failed to load dashboard data');
      }
    } on DioException catch (e) {
      final responseData = e.response?.data;
      final errorMessage =
          (responseData is Map<String, dynamic>
              ? responseData['message']
              : null) ??
          e.message ??
          'Unknown Server Error';
      throw ServerException(
        message: errorMessage,
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<StudentProfileModel> getStudentProfile(String token) async {
    const url = 'v1/student/profile';

    try {
      final response = await dio.get(
        url,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        if (response.data['student_profile'] != null) {
          return StudentProfileModel.fromJson(response.data['student_profile']);
        } else {
          // Fallback if structure is different
          return StudentProfileModel.fromJson(response.data);
        }
      } else {
        throw ServerException(message: 'Failed to load profile data');
      }
    } on DioException catch (e) {
      final errorMessage =
          e.response?.data['message'] ?? e.message ?? 'Unknown Server Error';
      throw ServerException(
        message: errorMessage,
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<StudentProfileModel> updateStudentProfile(
    String token,
    Map<String, dynamic> payload,
  ) async {
    const endpoint = 'v1/student/profile';

    try {
      final requestData = Map<String, dynamic>.from(payload);
      final imageFile = requestData.remove('profile_pic_file');

      dynamic body = requestData;
      if (imageFile is File) {
        final filename = imageFile.path.split(Platform.pathSeparator).last;
        requestData['profile_pic'] = await MultipartFile.fromFile(
          imageFile.path,
          filename: filename,
        );
        // Laravel handles multipart updates more reliably with method override.
        requestData['_method'] = 'PUT';
        body = FormData.fromMap(requestData);
      }

      final response = imageFile is File
          ? await dio.post(
              endpoint,
              data: body,
              options: Options(
                headers: {
                  'Authorization': 'Bearer $token',
                  'Accept': 'application/json',
                },
              ),
            )
          : await dio.put(
              endpoint,
              data: body,
              options: Options(
                headers: {
                  'Authorization': 'Bearer $token',
                  'Accept': 'application/json',
                },
              ),
            );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final profileData =
              data['student_profile'] ??
              data['data'] ??
              data['profile'] ??
              data;
          if (profileData is Map<String, dynamic>) {
            return StudentProfileModel.fromJson(profileData);
          }
        }

        return getStudentProfile(token);
      }

      throw ServerException(message: 'Failed to update profile');
    } on DioException catch (e) {
      final message = (e.response?.data is Map<String, dynamic>)
          ? (e.response?.data['message']?.toString() ?? e.message)
          : e.message;
      throw ServerException(
        message: message ?? 'Failed to update profile',
        statusCode: e.response?.statusCode,
      );
    }
  }
}
