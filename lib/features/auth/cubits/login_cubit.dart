import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nayax_shop/core/errors/error_response.dart';
import 'package:nayax_shop/features/auth/cubits/login_state.dart';
import 'package:nayax_shop/features/auth/repositories/auth_repository.dart';

class LoginCubit extends Cubit<LoginState> {
  final AuthRepository _repository;
  final formKey = GlobalKey<FormState>();
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  LoginCubit({required AuthRepository repository})
    : _repository = repository,
      super(const LoginState());

  String? validateUsername(String? value) {
    if (value == null || value.trim().isEmpty) return 'Username is required';
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    return null;
  }

  void togglePasswordVisibility() {
    if (isClosed) return;
    emit(state.copyWith(obscurePassword: !state.obscurePassword));
  }

  Future<void> login() async {
    if (isClosed || state.isLoading) return;

    final username = usernameController.text.trim();
    final password = passwordController.text;
    final isUsernameValid = validateUsername(username) == null;
    final isPasswordValid = validatePassword(password) == null;
    final isFormValid = formKey.currentState?.validate() ?? true;

    if (!isUsernameValid || !isPasswordValid || !isFormValid) return;

    emit(
      state.copyWith(
        status: LoginStatus.loading,
        user: () => null,
        errorMessage: () => null,
      ),
    );

    try {
      final user = await _repository.login(
        username: username,
        password: password,
      );

      if (isClosed) return;

      emit(state.copyWith(status: LoginStatus.success, user: () => user));
    } on ErrorResponse catch (e) {
      if (isClosed) return;

      emit(
        state.copyWith(
          status: LoginStatus.failure,
          errorMessage: () => e.message,
        ),
      );
    }
  }

  @override
  Future<void> close() {
    usernameController.dispose();
    passwordController.dispose();
    return super.close();
  }
}
