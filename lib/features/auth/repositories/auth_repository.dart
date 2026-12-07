import 'package:nayax_shop/features/auth/models/user.dart';

abstract class AuthRepository {
  Future<User> login({required String username, required String password});
  Future<User?> getUser();
}
