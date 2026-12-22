import 'package:dio/dio.dart';

const local = 'http://127.0.0.1:8000/api/'; // Use 10.0.2.2 for Android Emulator
const production = 'https://coachingsheba.com/api/';

class DioClient {
  static Dio create() {
    final dio = Dio(
      BaseOptions(
        baseUrl: production,
        connectTimeout: const Duration(seconds: 25),
        receiveTimeout: const Duration(seconds: 45),
        headers: {'Accept': 'application/json'},
      ),
    );

    dio.interceptors.add(LogInterceptor(responseBody: true)); // Debug logs
    return dio;
  }
}
