import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/error/exceptions.dart';
import '../models/user_model.dart';

abstract class AuthLocalDataSource {
  Future<void> cacheToken(String token);
  Future<void> cacheUser(UserModel user);
  Future<void> cacheInstitute(UserModel user);
  Future<String> getLastToken();
  Future<UserModel> getLastUser();
  Future<void> logout();
  Future<bool> isLoggedIn();
  Future<void> saveCredentials(String email, String password);
  Future<Map<String, String>?> getCredentials();
  Future<void> clearCredentials();
  Future<String> cacheInstituteProfileImage(String url, String cacheKey);
}

const cachedTokenKey = 'CACHED_TOKEN';
const cachedUserKey = 'CACHED_USER';
const cachedInstituteKey = 'CACHED_INSTITUTE';
const cachedEmailKey = 'CACHED_EMAIL';
const cachedPasswordKey = 'CACHED_PASSWORD';

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final FlutterSecureStorage secureStorage;
  final SharedPreferences sharedPreferences;
  final Dio dio;

  AuthLocalDataSourceImpl({
    required this.secureStorage,
    required this.sharedPreferences,
    required this.dio,
  });

  @override
  Future<void> cacheToken(String token) async {
    await secureStorage.write(key: cachedTokenKey, value: token);
  }

  @override
  Future<void> cacheUser(UserModel user) {
    return sharedPreferences.setString(
      cachedUserKey,
      json.encode(user.toMap()),
    );
  }

  @override
  Future<void> cacheInstitute(UserModel user) {
    return sharedPreferences.setString(
      cachedInstituteKey,
      json.encode(user.toMap()),
    );
  }

  @override
  Future<String> getLastToken() async {
    final token = await secureStorage.read(key: cachedTokenKey);
    if (token != null) {
      return token;
    } else {
      throw const CacheException(message: 'No token found');
    }
  }

  @override
  Future<UserModel> getLastUser() {
    final jsonString = sharedPreferences.getString(cachedUserKey);
    if (jsonString != null) {
      return Future.value(UserModel.fromMap(json.decode(jsonString)));
    } else {
      throw const CacheException(message: 'No user found');
    }
  }

  @override
  Future<void> logout() async {
    await secureStorage.delete(key: cachedTokenKey);
    await sharedPreferences.remove(cachedUserKey);
  }

  @override
  Future<bool> isLoggedIn() async {
    final token = await secureStorage.read(key: cachedTokenKey);
    return token != null;
  }

  @override
  Future<void> saveCredentials(String email, String password) async {
    await secureStorage.write(key: cachedEmailKey, value: email);
    await secureStorage.write(key: cachedPasswordKey, value: password);
  }

  @override
  Future<Map<String, String>?> getCredentials() async {
    final email = await secureStorage.read(key: cachedEmailKey);
    final password = await secureStorage.read(key: cachedPasswordKey);
    if (email != null && password != null) {
      return {'email': email, 'password': password};
    }
    return null;
  }

  @override
  Future<void> clearCredentials() async {
    await secureStorage.delete(key: cachedEmailKey);
    await secureStorage.delete(key: cachedPasswordKey);
  }

  @override
  Future<String> cacheInstituteProfileImage(String url, String cacheKey) async {
    // ১. ওয়েবে ইমেজ ক্যাশিং স্কিপ করুন (ওয়েবে ব্রাউজার নিজেই ক্যাশ করে)
    if (kIsWeb) {
      return url; // ওয়েবে অরিজিনাল URL-ই রিটার্ন করে দিন
    }

    try {
      final dir = await getApplicationDocumentsDirectory();
      // Ensure the filename is safe
      final filename = '${cacheKey}_profile.jpg';
      final savePath = '${dir.path}/$filename';
      final file = File(savePath);

      final urlCacheKey = 'CACHE_URL_$cacheKey';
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
      throw CacheException(message: 'Failed to download image: $e');
    }
  }
}
