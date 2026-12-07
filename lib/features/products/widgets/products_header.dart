import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nayax_shop/core/extensions/theme_context_extension.dart';
import 'package:nayax_shop/core/extensions/theme_data_extension.dart';
import 'package:nayax_shop/features/products/cubits/products_cubit.dart';
import 'package:nayax_shop/features/products/cubits/products_state.dart';
import 'package:nayax_shop/features/products/formatters/category_label.dart';

class ProductsHeader extends StatelessWidget {
  const ProductsHeader({super.key, required this.onFilter});

  final VoidCallback onFilter;

  @override
  Widget build(BuildContext context) {
    final secondaryStyle = context.themeData.textTheme.bodyMedium?.copyWith(
      color: context.themeData.colors.onSurfaceVariant,
    );

    return Padding(
      padding: EdgeInsets.all(context.themeData.spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Products',
            style: context.themeData.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: context.themeData.spacing.xs),
          Text('Explore our product catalog.', style: secondaryStyle),
          SizedBox(height: context.themeData.spacing.lg),
          BlocBuilder<ProductsCubit, ProductsState>(
            buildWhen: (previous, current) =>
                previous.selectedCategory != current.selectedCategory ||
                previous.total != current.total,
            builder: (context, state) {
              final total = state.total;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: onFilter,
                      icon: const Icon(Icons.filter_list),
                      label: Text(categoryLabel(state.selectedCategory)),
                    ),
                  ),
                  SizedBox(height: context.themeData.spacing.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (total != null)
                        Text(
                          total == 1 ? '1 product' : '$total products',
                          style: secondaryStyle,
                        ),
                      Text('Sort by title (A - Z)', style: secondaryStyle),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
