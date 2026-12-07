import 'package:flutter/material.dart';
import 'package:nayax_shop/core/extensions/theme_context_extension.dart';
import 'package:nayax_shop/core/extensions/theme_data_extension.dart';

class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.url,
    this.fit = BoxFit.contain,
    this.fallbackIcon = Icons.broken_image_outlined,
  });

  final String url;
  final BoxFit fit;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final fallback = Center(
      child: Icon(
        fallbackIcon,
        color: context.themeData.colors.onSurfaceVariant,
      ),
    );

    return ColoredBox(
      color: context.themeData.colors.surfaceContainer,
      child: SizedBox.expand(
        child: url.isEmpty
            ? fallback
            : Image.network(
                url,
                fit: fit,
                errorBuilder: (context, error, stackTrace) => fallback,
              ),
      ),
    );
  }
}
