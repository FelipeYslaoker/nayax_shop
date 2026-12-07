import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nayax_shop/features/auth/cubits/login_cubit.dart';
import 'package:nayax_shop/features/auth/models/user.dart';
import 'package:nayax_shop/features/auth/repositories/auth_repository.dart';
import 'package:nayax_shop/features/auth/views/login_page.dart';
import 'package:nayax_shop/features/products/cubits/products_cubit.dart';
import 'package:nayax_shop/features/products/models/product.dart';
import 'package:nayax_shop/features/products/repositories/products_repository.dart';
import 'package:nayax_shop/features/products/views/product_details_page.dart';
import 'package:nayax_shop/features/products/views/products_page.dart';

class AppRoutes {
  static Route<void> login() {
    return MaterialPageRoute(
      builder: (context) => BlocProvider(
        create: (context) =>
            LoginCubit(repository: context.read<AuthRepository>()),
        child: const LoginPage(),
      ),
    );
  }

  static Route<void> products({required User user}) {
    return MaterialPageRoute(
      builder: (context) => BlocProvider(
        create: (context) => ProductsCubit(
          repository: context.read<ProductsRepository>(),
          user: user,
        )..loadProducts(),
        child: const ProductsPage(),
      ),
    );
  }

  static Route<void> productDetails({required Product product}) {
    return MaterialPageRoute(
      builder: (_) => ProductDetailsPage(product: product),
    );
  }
}
