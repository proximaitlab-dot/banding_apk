import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../../core/error/exceptions.dart';

abstract class StudentLocalDataSource {
  Future<String> cacheStudentProfileImage(String url, String cacheKey);
}

class StudentLocalDataSourceImpl implements StudentLocalDataSource {
  final SharedPreferences sharedPreferences;
  final Dio dio;

  StudentLocalDataSourceImpl({
    required this.sharedPreferences,
    required this.dio,
  });

  @override
  Future<String> cacheStudentProfileImage(String url, String cacheKey) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      // Ensure the filename is safe and unique
      final filename = 'student_${cacheKey}_profile.jpg';
      final savePath = '${dir.path}/$filename';
      final file = File(savePath);

      final urlCacheKey = 'CACHE_STUDENT_URL_$cacheKey';
      final lastCachedUrl = sharedPreferences.getString(urlCacheKey);

      // Check if we can skip download
      if (lastCachedUrl == url && await file.exists()) {
        return savePath;
      }

      await dio.download(url, savePath);

      // Update the cached URL reference
      await sharedPreferences.setString(urlCacheKey, url);

      return savePath;
    } catch (e) {
      throw CacheException(message: 'Failed to download student image: $e');
    }
  }
}
