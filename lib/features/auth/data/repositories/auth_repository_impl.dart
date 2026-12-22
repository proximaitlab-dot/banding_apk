import 'package:coachingsheba/core/utils/typedef.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../datasources/auth_local_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });
  @override
  ResultFuture<User> login({
    required String email,
    required String password,
  }) async {
    try {
      //
      var userModel = await remoteDataSource.login(email, password);

      //  image caching
      if (userModel.instituteProfileUrl != null) {
        try {
          final localPath = await localDataSource.cacheInstituteProfileImage(
            userModel.instituteProfileUrl!,
            'institute_${userModel.instituteId}',
          );
          userModel = userModel.copyWith(instituteProfileUrl: localPath);
        } catch (e) {
          debugPrint('Non-critical: Image cache failed: $e');
          // ইমেজ সেভ না হলেও আমরা ইউজার মডেলের অরিজিনাল ইউআরএল রেখে দেব
        }
      }

      // ৩. টোকেন ও ইউজার ডাটা ক্যাশিং (আলাদা সেফ ব্লক)
      try {
        if (userModel.token != null) {
          await localDataSource.cacheToken(userModel.token!);
        }
        await localDataSource.cacheUser(userModel);
      } catch (e) {
        debugPrint('Non-critical: User data caching failed: $e');
      }

      // ৪. নিশ্চিতভাবে ডাটা রিটার্ন করা
      return Right(userModel);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e, stackTrace) {
      // ৫. এটিই সবথেকে গুরুত্বপূর্ণ: সব ধরণের Unknown Error/TypeError ধরার জন্য
      debugPrint('Fatal Repo Error: $e\n$stackTrace');
      return Left(
        ServerFailure("লগইন প্রসেসে সমস্যা হয়েছে। আবার চেষ্টা করুন।"),
      );
    }
  }

  @override
  Future<void> logout() async {
    await localDataSource.logout();
  }

  @override
  Future<bool> isLoggedIn() async {
    return await localDataSource.isLoggedIn();
  }

  @override
  Future<void> saveCredentials(String email, String password) async {
    await localDataSource.saveCredentials(email, password);
  }

  @override
  Future<Map<String, String>?> getCredentials() async {
    return await localDataSource.getCredentials();
  }

  @override
  Future<void> clearCredentials() async {
    await localDataSource.clearCredentials();
  }

  @override
  Future<User?> getCurrentUser() async {
    try {
      final userModel = await localDataSource.getLastUser();
      return userModel;
    } catch (_) {
      return null;
    }
  }
}
