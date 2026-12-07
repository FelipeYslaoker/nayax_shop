import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nayax_shop/core/extensions/theme_context_extension.dart';
import 'package:nayax_shop/core/extensions/theme_data_extension.dart';
import 'package:nayax_shop/features/products/cubits/products_cubit.dart';
import 'package:nayax_shop/features/products/cubits/products_state.dart';
import 'package:nayax_shop/features/products/formatters/category_label.dart';
import 'package:nayax_shop/features/products/widgets/products_feedback.dart';

class CategoryFilterSheet extends StatefulWidget {
  const CategoryFilterSheet({super.key, required this.appliedCategory});

  final String appliedCategory;

  @override
  State<CategoryFilterSheet> createState() => _CategoryFilterSheetState();
}

class _CategoryFilterSheetState extends State<CategoryFilterSheet> {
  late String _selection = widget.appliedCategory;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: FractionallySizedBox(
        heightFactor: 0.75,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            context.themeData.spacing.lg,
            0,
            context.themeData.spacing.lg,
            context.themeData.spacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Filter by category',
                      style: context.themeData.textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              Expanded(
                child: BlocBuilder<ProductsCubit, ProductsState>(
                  buildWhen: (previous, current) =>
                      previous.categories != current.categories ||
                      previous.categoriesStatus != current.categoriesStatus ||
                      previous.errorMessageLoadingCategories !=
                          current.errorMessageLoadingCategories,
                  builder: (context, state) {
                    return RadioGroup<String>(
                      groupValue: _selection,
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _selection = value);
                        }
                      },
                      child: ListView(
                        children: [
                          for (final category in [
                            ProductsState.allCategories,
                            ...state.categories,
                          ])
                            RadioListTile<String>(
                              title: Text(categoryLabel(category)),
                              value: category,
                            ),
                          if (state.isLoadingCategories)
                            Padding(
                              padding: EdgeInsets.all(
                                context.themeData.spacing.lg,
                              ),
                              child: const Center(
                                child: CircularProgressIndicator(),
                              ),
                            ),
                          if (state.categoriesStatus ==
                              CategoriesStatus.failure)
                            ProductsFeedback(
                              message:
                                  state.errorMessageLoadingCategories ??
                                  'Could not load categories.',
                              actionLabel: 'Retry',
                              onAction: context
                                  .read<ProductsCubit>()
                                  .loadCategories,
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(_selection),
                child: const Text('Apply filter'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
