import 'package:flutter/material.dart';
import 'package:nayax_shop/core/extensions/theme_context_extension.dart';
import 'package:nayax_shop/core/extensions/theme_data_extension.dart';
import 'package:nayax_shop/core/widgets/app_network_image.dart';
import 'package:nayax_shop/features/auth/models/user.dart';

class ProductsDrawer extends StatelessWidget {
  const ProductsDrawer({super.key, required this.user, required this.onLogout});

  final User user;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final secondaryStyle = context.themeData.textTheme.bodyMedium?.copyWith(
      color: context.themeData.colors.onSurfaceVariant,
    );

    return Drawer(
      child: SafeArea(
        child: ListView(
          children: [
            Padding(
              padding: EdgeInsets.all(context.themeData.spacing.xxl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipOval(
                    child: SizedBox.square(
                      dimension: 64,
                      child: AppNetworkImage(
                        url: user.profileImage,
                        fit: BoxFit.cover,
                        fallbackIcon: Icons.person_outline,
                      ),
                    ),
                  ),
                  SizedBox(height: context.themeData.spacing.md),
                  Text(
                    '${user.firstName} ${user.lastName}',
                    style: context.themeData.textTheme.titleMedium,
                  ),
                  Text(user.email, style: secondaryStyle),
                  Text('@${user.username}', style: secondaryStyle),
                  Text('ID ${user.id}', style: secondaryStyle),
                ],
              ),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Log out'),
              onTap: onLogout,
            ),
          ],
        ),
      ),
    );
  }
}
