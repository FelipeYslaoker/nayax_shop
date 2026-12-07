import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nayax_shop/core/extensions/theme_context_extension.dart';
import 'package:nayax_shop/core/extensions/theme_data_extension.dart';
import 'package:nayax_shop/features/products/cubits/products_cubit.dart';
import 'package:nayax_shop/features/products/cubits/products_state.dart';
import 'package:nayax_shop/features/products/widgets/products_feedback.dart';

class ProductsPaginationFooter extends StatelessWidget {
  const ProductsPaginationFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductsCubit, ProductsState>(
      buildWhen: (previous, current) =>
          previous.status != current.status ||
          previous.products.isEmpty != current.products.isEmpty ||
          previous.paginationStatus != current.paginationStatus ||
          previous.hasMore != current.hasMore ||
          previous.errorMessageLoadingMore != current.errorMessageLoadingMore,
      builder: (context, state) {
        if (state.status != ProductsStatus.success || state.products.isEmpty) {
          return const SizedBox.shrink();
        }

        switch (state.paginationStatus) {
          case PaginationStatus.loading:
            return Padding(
              padding: EdgeInsets.all(context.themeData.spacing.lg),
              child: const Center(child: CircularProgressIndicator()),
            );
          case PaginationStatus.failure:
            return ProductsFeedback(
              message:
                  state.errorMessageLoadingMore ??
                  'Could not load more products.',
              actionLabel: 'Retry',
              onAction: context.read<ProductsCubit>().retryLoadMoreProducts,
            );
          case PaginationStatus.idle when state.hasMore:
            return SizedBox(height: context.themeData.spacing.lg);
          case PaginationStatus.idle:
            return const ProductsFeedback(
              message: 'You’ve reached the end of the catalog.',
            );
        }
      },
    );
  }
}
