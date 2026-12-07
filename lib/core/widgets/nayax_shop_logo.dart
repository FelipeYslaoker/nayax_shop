import 'package:flutter/material.dart';
import 'package:nayax_shop/core/extensions/theme_context_extension.dart';
import 'package:nayax_shop/core/extensions/theme_data_extension.dart';

class NayaxShopLogo extends StatelessWidget {
  final double size;
  const NayaxShopLogo({super.key, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: context.themeData.colorScheme.primary,
        borderRadius: BorderRadius.circular(context.themeData.radius.sm),
      ),
      padding: EdgeInsets.all(context.themeData.spacing.xs),
      child: Icon(
        Icons.shopping_bag_outlined,
        color: context.themeData.colorScheme.onPrimary,
      ),
    );
  }
}
