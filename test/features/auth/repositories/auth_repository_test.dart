import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nayax_shop/core/errors/error_response.dart';
import 'package:nayax_shop/features/auth/repositories/auth_repository_impl.dart';

import '../../../helpers/fixture.dart';

class MockDio extends Mock implements Dio {}

void main() {
  group('AuthRepository', () {
    const path = '/user/login';
    const username = 'emilys';
    const password = 'emilyspass';
    const credentials = {'username': username, 'password': password};

    late AuthRepositoryImpl repository;
    late MockDio dio;

    setUp(() {
      dio = MockDio();
      repository = AuthRepositoryImpl(dio: dio);
    });

    test('should authenticate user successfully', () async {
      // Arrange
      final data = jsonDecode(fixture('auth/login_success.json'));

      when(() => dio.post(path, data: credentials)).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: path),
          statusCode: 200,
          data: data,
        ),
      );

      // Act
      final user = await repository.login(
        username: username,
        password: password,
      );

      // Assert
      expect(user.id, 1);
      expect(user.username, username);
      expect(user.firstName, 'Emily');
      expect(user.lastName, 'Johnson');
      expect(user.email, 'emily.johnson@x.dummyjson.com');
      expect(user.gender, 'female');
      expect(user.profileImage, 'https://dummyjson.com/icon/emilys/128');

      verify(() => dio.post(path, data: credentials)).called(1);
    });

    test('should throw an ErrorResponse for invalid credentials', () async {
      // Arrange
      const invalidUsername = 'invalid-user';
      const invalidPassword = 'invalid-password';
      const invalidCredentials = {
        'username': invalidUsername,
        'password': invalidPassword,
      };
      final data = jsonDecode(fixture('auth/invalid_credentials.json'));
      final requestOptions = RequestOptions(path: path);

      when(() => dio.post(path, data: invalidCredentials)).thenAnswer(
        (_) async => throw DioException(
          requestOptions: requestOptions,
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: requestOptions,
            statusCode: 400,
            data: data,
          ),
        ),
      );

      // Act
      final result = repository.login(
        username: invalidUsername,
        password: invalidPassword,
      );

      // Assert
      await expectLater(
        result,
        throwsA(
          isA<ErrorResponse>().having(
            (error) => error.message,
            'message',
            'Invalid credentials',
          ),
        ),
      );
    });

    test(
      'should throw an ErrorResponse on a connection failure without a response',
      () async {
        // Arrange
        when(() => dio.post(path, data: credentials)).thenAnswer(
          (_) async => throw DioException(
            requestOptions: RequestOptions(path: path),
            type: DioExceptionType.connectionError,
          ),
        );

        // Act
        final result = repository.login(username: username, password: password);

        // Assert
        await expectLater(
          result,
          throwsA(
            isA<ErrorResponse>().having(
              (error) => error.message,
              'message',
              'Could not connect to the server. Check your connection and try again.',
            ),
          ),
        );
      },
    );

    test('should throw an ErrorResponse on a receive timeout', () async {
      // Arrange
      when(() => dio.post(path, data: credentials)).thenAnswer(
        (_) async => throw DioException(
          requestOptions: RequestOptions(path: path),
          type: DioExceptionType.receiveTimeout,
        ),
      );

      // Act
      final result = repository.login(username: username, password: password);

      // Assert
      await expectLater(
        result,
        throwsA(
          isA<ErrorResponse>().having(
            (error) => error.message,
            'message',
            'The server took too long to respond. Try again.',
          ),
        ),
      );
    });
  });
}
