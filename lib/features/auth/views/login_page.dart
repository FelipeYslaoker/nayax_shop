import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nayax_shop/core/extensions/theme_context_extension.dart';
import 'package:nayax_shop/core/extensions/theme_data_extension.dart';
import 'package:nayax_shop/core/routes/app_routes.dart';
import 'package:nayax_shop/core/widgets/nayax_shop_logo.dart';
import 'package:nayax_shop/features/auth/cubits/login_cubit.dart';
import 'package:nayax_shop/features/auth/cubits/login_state.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<LoginCubit>();

    return Scaffold(
      body: Center(
        child: BlocListener<LoginCubit, LoginState>(
          listenWhen: (previous, current) => previous.status != current.status,
          listener: (context, state) {
            if (state.status == LoginStatus.failure) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
            }
            if (state.status == LoginStatus.success) {
              Navigator.of(
                context,
              ).pushReplacement(AppRoutes.products(user: state.user!));
            }
          },
          child: Form(
            key: cubit.formKey,
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: context.themeData.spacing.lg,
                ),
                child:
                    BlocSelector<
                      LoginCubit,
                      LoginState,
                      ({bool isLoading, bool obscurePassword})
                    >(
                      selector: (state) => (
                        isLoading: state.isLoading,
                        obscurePassword: state.obscurePassword,
                      ),
                      builder: (context, selection) {
                        final (:isLoading, :obscurePassword) = selection;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(children: [NayaxShopLogo()]),
                            SizedBox(height: context.themeData.spacing.xs),
                            Text(
                              'Welcome\nback.',
                              style: context.themeData.textTheme.headlineLarge
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            SizedBox(height: context.themeData.spacing.xs),
                            Text(
                              'Sign in to explore our product catalog.',
                              style: TextStyle(
                                color: context
                                    .themeData
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                            ),
                            SizedBox(height: context.themeData.spacing.md),
                            TextFormField(
                              controller: cubit.usernameController,
                              validator: cubit.validateUsername,
                              textInputAction: TextInputAction.next,
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                              enabled: !isLoading,
                              decoration: const InputDecoration(
                                prefixIcon: Icon(Icons.person_outline),
                                isDense: true,
                                label: Text('Username'),
                              ),
                            ),
                            SizedBox(height: context.themeData.spacing.lg),
                            TextFormField(
                              controller: cubit.passwordController,
                              validator: cubit.validatePassword,
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: isLoading
                                  ? null
                                  : (_) => cubit.login(),
                              enabled: !isLoading,
                              obscureText: obscurePassword,
                              decoration: InputDecoration(
                                isDense: true,
                                label: const Text('Password'),
                                prefixIcon: Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                  onPressed: isLoading
                                      ? null
                                      : cubit.togglePasswordVisibility,
                                  tooltip: obscurePassword
                                      ? 'Show password'
                                      : 'Hide password',
                                  icon: Icon(
                                    obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: context.themeData.spacing.lg),
                            FilledButton(
                              onPressed: isLoading ? null : cubit.login,
                              child: isLoading
                                  ? SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: const CircularProgressIndicator(),
                                    )
                                  : const Text('Sign in'),
                            ),
                          ],
                        );
                      },
                    ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
