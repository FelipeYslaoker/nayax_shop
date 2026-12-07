import 'package:flutter/material.dart';
import 'package:nayax_shop/core/extensions/theme_context_extension.dart';
import 'package:nayax_shop/core/extensions/theme_data_extension.dart';
import 'package:nayax_shop/features/products/formatters/product_price.dart';
import 'package:nayax_shop/features/products/models/product.dart';
import 'package:nayax_shop/features/products/widgets/product_image_carousel.dart';

class ProductDetailsPage extends StatelessWidget {
  const ProductDetailsPage({super.key, required this.product});

  final Product product;

  List<String> get images {
    final images = product.images
        .where((url) => url.trim().isNotEmpty)
        .toList();
    if (images.isEmpty && product.thumbnail.trim().isNotEmpty) {
      images.add(product.thumbnail);
    }
    return images;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Product details')),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(context.themeData.spacing.lg),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ProductImageCarousel(images: images),
                  SizedBox(height: context.themeData.spacing.xxl),
                  Semantics(
                    header: true,
                    child: Text(
                      product.title,
                      style: context.themeData.textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  SizedBox(height: context.themeData.spacing.md),
                  Text(
                    formatProductPrice(product.price),
                    style: context.themeData.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: context.themeData.colors.onPrimaryContainer,
                    ),
                  ),
                  SizedBox(height: context.themeData.spacing.md),
                  Text(
                    'Product ID ${product.id}',
                    style: context.themeData.textTheme.bodyMedium?.copyWith(
                      color: context.themeData.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
