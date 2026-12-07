import 'package:nayax_shop/core/errors/error_mapper.dart';
import 'package:nayax_shop/features/auth/models/user.dart';
import 'package:nayax_shop/features/auth/repositories/auth_repository.dart';
import 'package:dio/dio.dart';

class AuthRepositoryImpl implements AuthRepository {
  final Dio dio;

  AuthRepositoryImpl({required this.dio});

  User? _user;

  @override
  Future<User?> getUser() async {
    return _user;
  }

  @override
  Future<User> login({
    required String username,
    required String password,
  }) async {
    try {
      final loginResponse = await dio.post(
        '/user/login',
        data: {'username': username, 'password': password},
      );
      _user = User.fromMap(loginResponse.data);
      return _user!;
    } catch (e, stackTrace) {
      Error.throwWithStackTrace(
        ErrorMapper.fromException(
          e,
          stackTrace: stackTrace,
          operation: 'AuthRepositoryImpl.login (POST /user/login)',
        ),
        stackTrace,
      );
    }
  }
}
