import 'package:flutter/material.dart';
import 'package:nayax_shop/core/extensions/theme_context_extension.dart';
import 'package:nayax_shop/core/extensions/theme_data_extension.dart';
import 'package:nayax_shop/core/widgets/app_network_image.dart';

class ProductImageCarousel extends StatefulWidget {
  const ProductImageCarousel({super.key, required this.images});

  final List<String> images;

  @override
  State<ProductImageCarousel> createState() => _ProductImageCarouselState();
}

class _ProductImageCarouselState extends State<ProductImageCarousel> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AspectRatio(
          aspectRatio: 5 / 4,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(context.themeData.radius.lg),
            child: widget.images.length <= 1
                ? AppNetworkImage(
                    url: widget.images.firstOrNull ?? '',
                    fallbackIcon: widget.images.isEmpty
                        ? Icons.image_outlined
                        : Icons.broken_image_outlined,
                  )
                : PageView.builder(
                    itemCount: widget.images.length,
                    onPageChanged: (index) =>
                        setState(() => _currentIndex = index),
                    itemBuilder: (context, index) =>
                        AppNetworkImage(url: widget.images[index]),
                  ),
          ),
        ),
        if (widget.images.length > 1) ...[
          SizedBox(height: context.themeData.spacing.md),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: context.themeData.spacing.xs,
            runSpacing: context.themeData.spacing.xs,
            children: [
              for (var dot = 0; dot < widget.images.length; dot++)
                Container(
                  width: dot == _currentIndex
                      ? context.themeData.spacing.xl
                      : context.themeData.spacing.sm,
                  height: context.themeData.spacing.sm,
                  decoration: BoxDecoration(
                    color: dot == _currentIndex
                        ? context.themeData.colors.onPrimaryContainer
                        : context.themeData.colors.outlineVariant,
                    borderRadius: BorderRadius.circular(
                      context.themeData.radius.sm,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
