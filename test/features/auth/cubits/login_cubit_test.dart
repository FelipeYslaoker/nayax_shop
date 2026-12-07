import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nayax_shop/core/errors/error_response.dart';
import 'package:nayax_shop/features/auth/cubits/login_cubit.dart';
import 'package:nayax_shop/features/auth/cubits/login_state.dart';
import 'package:nayax_shop/features/auth/models/user.dart';
import 'package:nayax_shop/features/auth/repositories/auth_repository.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  // O LoginCubit acessa GlobalKey.currentState durante a validação do formulário
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LoginCubit', () {
    const username = 'emilys';
    const password = 'emilyspass';
    const user = User(
      id: 1,
      username: username,
      email: 'emilys@example.com',
      firstName: 'Emily',
      lastName: 'Silva',
      gender: 'female',
      profileImage: 'https://example.com/image.jpg',
    );

    late AuthRepository repository;
    late LoginCubit cubit;

    setUp(() {
      repository = MockAuthRepository();
      cubit = LoginCubit(repository: repository);
    });

    tearDown(() async {
      if (!cubit.isClosed) await cubit.close();
    });

    group('validation', () {
      test('should validate the username', () {
        // Act
        final nullError = cubit.validateUsername(null);
        final emptyError = cubit.validateUsername('');
        final blankError = cubit.validateUsername('   ');
        final validError = cubit.validateUsername(username);

        // Assert
        expect(nullError, 'Username is required');
        expect(emptyError, 'Username is required');
        expect(blankError, 'Username is required');
        expect(validError, isNull);
      });

      test('should validate the password', () {
        // Act
        final nullError = cubit.validatePassword(null);
        final emptyError = cubit.validatePassword('');
        final validError = cubit.validatePassword(password);

        // Assert
        expect(nullError, 'Password is required');
        expect(emptyError, 'Password is required');
        expect(validError, isNull);
      });

      test('should not authenticate with an invalid username', () async {
        // Arrange
        cubit.usernameController.text = '   ';
        cubit.passwordController.text = password;

        // Act
        await cubit.login();

        // Assert
        expect(cubit.state.status, LoginStatus.initial);
        verifyZeroInteractions(repository);
      });

      test('should not authenticate with an invalid password', () async {
        // Arrange
        cubit.usernameController.text = username;
        cubit.passwordController.text = '';

        // Act
        await cubit.login();

        // Assert
        expect(cubit.state.status, LoginStatus.initial);
        verifyZeroInteractions(repository);
      });
    });

    group('authentication', () {
      test(
        'should log in with a trimmed username and unchanged password',
        () async {
          // Arrange
          const originalPassword = '  $password  ';
          cubit.usernameController.text = '  $username  ';
          cubit.passwordController.text = originalPassword;
          when(
            () => repository.login(
              username: username,
              password: originalPassword,
            ),
          ).thenAnswer((_) async => user);

          final states = <LoginState>[];
          addTearDown(cubit.stream.listen(states.add).cancel);

          // Act
          await cubit.login();
          await pumpEventQueue(times: 1);

          // Assert
          expect(states.map((state) => state.status), [
            LoginStatus.loading,
            LoginStatus.success,
          ]);
          expect(cubit.state.user?.id, user.id);
          expect(cubit.state.user?.username, username);
          verify(
            () => repository.login(
              username: username,
              password: originalPassword,
            ),
          ).called(1);
        },
      );

      test(
        'should preserve credentials and allow retry after failure',
        () async {
          // Arrange
          const message = 'Invalid credentials';
          cubit.usernameController.text = username;
          cubit.passwordController.text = password;
          when(
            () => repository.login(username: username, password: password),
          ).thenAnswer(
            (_) async => throw const ErrorResponse(message: message),
          );

          final states = <LoginState>[];
          addTearDown(cubit.stream.listen(states.add).cancel);

          // Act
          await cubit.login();
          final savedUsername = cubit.usernameController.text;
          final savedPassword = cubit.passwordController.text;

          when(
            () => repository.login(username: username, password: password),
          ).thenAnswer((_) async => user);
          await cubit.login();
          await pumpEventQueue(times: 1);

          // Assert
          expect(states.map((state) => state.status), [
            LoginStatus.loading,
            LoginStatus.failure,
            LoginStatus.loading,
            LoginStatus.success,
          ]);
          expect(states[1].errorMessage, message);
          expect(states[2].errorMessage, isNull);
          expect(savedUsername, username);
          expect(savedPassword, password);
          verify(
            () => repository.login(username: username, password: password),
          ).called(2);
        },
      );

      test('should not authenticate while already loading', () async {
        // Arrange
        cubit.usernameController.text = username;
        cubit.passwordController.text = password;
        final response = Completer<User>();
        when(
          () => repository.login(username: username, password: password),
        ).thenAnswer((_) => response.future);

        final states = <LoginState>[];
        addTearDown(cubit.stream.listen(states.add).cancel);
        final operation = cubit.login();

        // Act
        final duplicate = cubit.login();
        response.complete(user);
        await Future.wait([operation, duplicate]);
        await pumpEventQueue(times: 1);

        // Assert
        expect(states.map((state) => state.status), [
          LoginStatus.loading,
          LoginStatus.success,
        ]);
        verify(
          () => repository.login(username: username, password: password),
        ).called(1);
        verifyNoMoreInteractions(repository);
      });
    });

    group('password visibility', () {
      test('should start hidden and toggle password visibility twice', () {
        // Arrange
        final initiallyObscured = cubit.state.obscurePassword;

        // Act
        cubit.togglePasswordVisibility();
        final obscuredAfterFirstToggle = cubit.state.obscurePassword;
        cubit.togglePasswordVisibility();

        // Assert
        expect(initiallyObscured, isTrue);
        expect(obscuredAfterFirstToggle, isFalse);
        expect(cubit.state.obscurePassword, isTrue);
      });
    });

    group('lifecycle', () {
      test('should ignore a pending login success after closing', () async {
        // Arrange
        cubit.usernameController.text = username;
        cubit.passwordController.text = password;
        final response = Completer<User>();
        when(
          () => repository.login(username: username, password: password),
        ).thenAnswer((_) => response.future);

        final states = <LoginState>[];
        addTearDown(cubit.stream.listen(states.add).cancel);
        final operation = cubit.login();

        // Act
        await cubit.close();
        response.complete(user);
        await operation;

        // Assert
        expect(states.map((state) => state.status), [LoginStatus.loading]);
      });

      test('should ignore a pending login failure after closing', () async {
        // Arrange
        cubit.usernameController.text = username;
        cubit.passwordController.text = password;
        final response = Completer<User>();
        when(
          () => repository.login(username: username, password: password),
        ).thenAnswer((_) => response.future);

        final states = <LoginState>[];
        addTearDown(cubit.stream.listen(states.add).cancel);
        final operation = cubit.login();

        // Act
        await cubit.close();
        response.completeError(
          const ErrorResponse(message: 'Invalid credentials'),
        );
        await operation;

        // Assert
        expect(states.map((state) => state.status), [LoginStatus.loading]);
      });
    });
  });
}
