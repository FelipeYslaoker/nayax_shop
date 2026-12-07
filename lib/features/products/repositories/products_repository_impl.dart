import 'package:dio/dio.dart';
import 'package:nayax_shop/core/models/paginated_response.dart';
import 'package:nayax_shop/core/errors/error_mapper.dart';
import 'package:nayax_shop/features/products/models/product.dart';
import 'package:nayax_shop/features/products/repositories/products_repository.dart';

class ProductsRepositoryImpl implements ProductsRepository {
  final Dio _dio;

  ProductsRepositoryImpl({required Dio dio}) : _dio = dio;

  @override
  Future<List<String>> getCategories() async {
    try {
      final response = await _dio.get('/products/category-list');
      final data = response.data;

      return List<String>.from(data);
    } catch (e, stackTrace) {
      Error.throwWithStackTrace(
        ErrorMapper.fromException(
          e,
          stackTrace: stackTrace,
          operation:
              'ProductsRepositoryImpl.getCategories (GET /products/category-list)',
        ),
        stackTrace,
      );
    }
  }

  @override
  Future<PaginatedResponse<Product>> getProducts({
    required int skip,
    required int limit,
    String? category,
  }) async {
    try {
      final response = await _dio.get(
        category == null ? '/products' : '/products/category/$category',
        queryParameters: {
          'limit': limit,
          'skip': skip,
          'sortBy': 'title',
          'order': 'asc',
        },
      );
      final data = response.data;

      return PaginatedResponse.fromMap(
        map: data,
        itemsKey: 'products',
        itemFromMap: Product.fromMap,
      );
    } catch (e, stackTrace) {
      Error.throwWithStackTrace(
        ErrorMapper.fromException(
          e,
          stackTrace: stackTrace,
          operation: category == null
              ? 'ProductsRepositoryImpl.getProducts (GET /products)'
              : 'ProductsRepositoryImpl.getProducts (GET /products/category/{category})',
        ),
        stackTrace,
      );
    }
  }
}
