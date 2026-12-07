import 'package:nayax_shop/features/auth/models/user.dart';

enum LoginStatus { initial, loading, success, failure }

class LoginState {
  final LoginStatus status;
  final bool obscurePassword;
  final User? user;
  final String? errorMessage;

  const LoginState({
    this.status = LoginStatus.initial,
    this.obscurePassword = true,
    this.user,
    this.errorMessage,
  });

  bool get isLoading => status == LoginStatus.loading;

  // Omita a função para manter o valor ou passe () => null para limpá-lo.
  LoginState copyWith({
    LoginStatus? status,
    bool? obscurePassword,
    User? Function()? user,
    String? Function()? errorMessage,
  }) {
    return LoginState(
      status: status ?? this.status,
      obscurePassword: obscurePassword ?? this.obscurePassword,
      user: user == null ? this.user : user(),
      errorMessage: errorMessage == null ? this.errorMessage : errorMessage(),
    );
  }
}
