import 'package:flutter/material.dart';
import 'package:nayax_shop/core/extensions/theme_context_extension.dart';
import 'package:nayax_shop/core/extensions/theme_data_extension.dart';
import 'package:nayax_shop/core/widgets/app_network_image.dart';
import 'package:nayax_shop/features/products/formatters/product_price.dart';
import 'package:nayax_shop/features/products/models/product.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, required this.onTap});

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: AppNetworkImage(url: product.thumbnail)),
            Padding(
              padding: EdgeInsets.all(context.themeData.spacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.themeData.textTheme.titleMedium,
                  ),
                  SizedBox(height: context.themeData.spacing.xs),
                  Text(
                    formatProductPrice(product.price),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.themeData.textTheme.titleSmall?.copyWith(
                      color: context.themeData.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProductSkeleton extends StatelessWidget {
  const ProductSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final decoration = BoxDecoration(
      color: context.themeData.colors.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(context.themeData.radius.xs),
    );

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ColoredBox(color: context.themeData.colors.surfaceContainer),
          ),
          Padding(
            padding: EdgeInsets.all(context.themeData.spacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FractionallySizedBox(
                  widthFactor: 0.8,
                  child: DecoratedBox(
                    decoration: decoration,
                    child: SizedBox(height: context.themeData.spacing.md),
                  ),
                ),
                SizedBox(height: context.themeData.spacing.xs),
                FractionallySizedBox(
                  widthFactor: 0.4,
                  child: DecoratedBox(
                    decoration: decoration,
                    child: SizedBox(height: context.themeData.spacing.md),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
