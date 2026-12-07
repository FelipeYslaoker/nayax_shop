import 'package:flutter/material.dart';
import 'package:nayax_shop/core/routes/app_routes.dart';
import 'package:nayax_shop/core/theme/app_theme.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nayax Shop',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,

      initialRoute: '/',
      onGenerateRoute: (settings) {
        return AppRoutes.login();
      },
    );
  }
}
