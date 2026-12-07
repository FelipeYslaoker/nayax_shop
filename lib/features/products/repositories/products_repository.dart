import 'package:nayax_shop/core/models/paginated_response.dart';
import 'package:nayax_shop/features/products/models/product.dart';

abstract class ProductsRepository {
  Future<PaginatedResponse<Product>> getProducts({
    required int skip,
    required int limit,
    String? category,
  });

  Future<List<String>> getCategories();
}
