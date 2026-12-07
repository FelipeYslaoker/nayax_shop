import 'package:flutter/material.dart';
import 'package:nayax_shop/core/extensions/theme_context_extension.dart';
import 'package:nayax_shop/core/extensions/theme_data_extension.dart';

class ProductsFeedback extends StatelessWidget {
  const ProductsFeedback({
    super.key,
    required this.message,
    this.title,
    this.icon,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final String? title;
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(context.themeData.spacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              color: context.themeData.colors.onSurfaceVariant,
              size: 32,
            ),
            SizedBox(height: context.themeData.spacing.sm),
          ],
          if (title != null) ...[
            Text(
              title!,
              style: context.themeData.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: context.themeData.spacing.xs),
          ],
          Text(
            message,
            textAlign: TextAlign.center,
            style: context.themeData.textTheme.bodyMedium?.copyWith(
              color: context.themeData.colors.onSurfaceVariant,
            ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ),
    );
  }
}
