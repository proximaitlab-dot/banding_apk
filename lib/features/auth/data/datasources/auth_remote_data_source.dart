import 'package:dio/dio.dart';
import '../../../../core/error/exceptions.dart'; // We will create this next

import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  AuthRemoteDataSource(Object object);

  Future<UserModel> login(String email, String password);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio dio;

  // We inject Dio here (via GetIt later)
  AuthRemoteDataSourceImpl({required this.dio});

  @override
  Future<UserModel> login(String email, String password) async {
    const url = 'v1/login';

    try {
      final response = await dio.post(
        url,
        data: {'email': email, 'password': password},
        // Laravel requires 'Accept: application/json' to return JSON errors
        // instead of redirecting back to a login page HTML.
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
        ),
      );

      // Dio automatically decodes the JSON.
      // response.data is ALREADY a Map<String, dynamic>.
      if (response.statusCode == 200) {
        // Assuming your Laravel structure is: { "data": { ...user... } }
        // The API returns the user object under the 'user' key, not 'data'
        final userMap = Map<String, dynamic>.from(response.data['user']);
        final token = response.data['token'] as String?;
        final instituteMap =
            response.data['institute'] as Map<String, dynamic>?;

        // Merge token into user map so UserModel can pick it up
        if (token != null) {
          userMap['token'] = token;
        }

        // Merge institute details
        if (instituteMap != null) {
          userMap['institute_id'] = instituteMap['id'];
          userMap['institute_name'] = instituteMap['name'];
          // Handle Logo URL
          // If it's a relative path, you might need to prepend the domain.
          // For now passing as is, assuming UI or helper handles it, or it's a full URL.
          // Based on user input "images/...", it looks relative.
          // You might strictly want to prepend 'https://coachingsheba.com/' if it's not starting with http
          String? logo = instituteMap['logo'];
          if (logo != null && !logo.startsWith('http')) {
            logo = 'https://coachingsheba.com/$logo';
          }
          userMap['institute_profile_url'] = logo;
        }

        return UserModel.fromMap(userMap);
      } else {
        throw ServerException(message: '');
      }
    } on DioException catch (e) {
      // Try to get the error message from the server response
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
}
