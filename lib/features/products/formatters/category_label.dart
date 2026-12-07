import 'package:nayax_shop/features/products/cubits/products_state.dart';

String categoryLabel(String category) {
  if (category == ProductsState.allCategories) return 'All categories';
  if (category.isEmpty) return category;
  final label = category.replaceAll('-', ' ');
  return label[0].toUpperCase() + label.substring(1);
}
