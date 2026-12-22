import '../../../../core/utils/typedef.dart';
import '../entities/user.dart';

abstract class AuthRepository {
  ResultFuture<User> login({required String email, required String password});
  Future<void> logout();
  Future<bool> isLoggedIn();
  Future<void> saveCredentials(String email, String password);
  Future<Map<String, String>?> getCredentials();
  Future<void> clearCredentials();
  Future<User?> getCurrentUser();
}
