import '../../../../core/utils/typedef.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class LoginUser {
  final AuthRepository repository;
  LoginUser(this.repository);

  ResultFuture<User> call(String email, String password) {
    return repository.login(email: email, password: password);
  }
}
