import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nayax_shop/core/extensions/theme_context_extension.dart';
import 'package:nayax_shop/core/extensions/theme_data_extension.dart';
import 'package:nayax_shop/features/products/cubits/products_cubit.dart';
import 'package:nayax_shop/features/products/cubits/products_state.dart';
import 'package:nayax_shop/features/products/models/product.dart';
import 'package:nayax_shop/features/products/widgets/product_card.dart';
import 'package:nayax_shop/features/products/widgets/products_feedback.dart';

class ProductsGrid extends StatelessWidget {
  const ProductsGrid({super.key, required this.onProductTap});

  final ValueChanged<Product> onProductTap;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductsCubit, ProductsState>(
      buildWhen: (previous, current) =>
          previous.status != current.status ||
          previous.products != current.products ||
          previous.errorMessage != current.errorMessage ||
          previous.selectedCategory != current.selectedCategory,
      builder: (context, state) {
        switch (state.status) {
          case ProductsStatus.initial:
          case ProductsStatus.loading:
            return _ProductTiles(
              count: 6,
              itemBuilder: (context, index) => const ProductSkeleton(),
            );
          case ProductsStatus.failure:
            return SliverToBoxAdapter(
              child: ProductsFeedback(
                icon: Icons.error_outline,
                title: 'Could not load products',
                message: state.errorMessage ?? 'Please try again.',
                actionLabel: 'Retry',
                onAction: context.read<ProductsCubit>().loadProducts,
              ),
            );
          case ProductsStatus.success when state.products.isEmpty:
            final isFiltered =
                state.selectedCategory != ProductsState.allCategories;

            return SliverToBoxAdapter(
              child: ProductsFeedback(
                icon: Icons.inventory_2_outlined,
                title: 'No products found',
                message: isFiltered
                    ? 'There are no products in this category.'
                    : 'The catalog is currently empty.',
                actionLabel: isFiltered ? 'Clear filter' : null,
                onAction: isFiltered
                    ? () => context.read<ProductsCubit>().applyCategory(
                        ProductsState.allCategories,
                      )
                    : null,
              ),
            );
          case ProductsStatus.success:
            return _ProductTiles(
              count: state.products.length,
              itemBuilder: (context, index) {
                final product = state.products[index];
                return ProductCard(
                  key: ValueKey(product.id),
                  product: product,
                  onTap: () => onProductTap(product),
                );
              },
            );
        }
      },
    );
  }
}

class _ProductTiles extends StatelessWidget {
  const _ProductTiles({required this.count, required this.itemBuilder});

  final int count;
  final IndexedWidgetBuilder itemBuilder;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: context.themeData.spacing.lg),
      sliver: SliverGrid.builder(
        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 240,
          mainAxisSpacing: context.themeData.spacing.md,
          crossAxisSpacing: context.themeData.spacing.md,
          mainAxisExtent: 250,
        ),
        itemCount: count,
        itemBuilder: itemBuilder,
      ),
    );
  }
}
