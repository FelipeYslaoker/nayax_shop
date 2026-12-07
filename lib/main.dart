import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nayax_shop/app.dart';
import 'package:nayax_shop/features/auth/repositories/auth_repository.dart';
import 'package:nayax_shop/features/auth/repositories/auth_repository_impl.dart';
import 'package:nayax_shop/features/products/repositories/products_repository.dart';
import 'package:nayax_shop/features/products/repositories/products_repository_impl.dart';

void main() {
  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<Dio>(
          create: (_) => Dio(
            BaseOptions(
              baseUrl: 'https://dummyjson.com',
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 30),
              sendTimeout: const Duration(seconds: 15),
            ),
          ),
        ),
        RepositoryProvider<AuthRepository>(
          create: (context) => AuthRepositoryImpl(dio: context.read<Dio>()),
        ),
        RepositoryProvider<ProductsRepository>(
          create: (context) => ProductsRepositoryImpl(dio: context.read<Dio>()),
        ),
      ],
      child: App(),
    ),
  );
}
