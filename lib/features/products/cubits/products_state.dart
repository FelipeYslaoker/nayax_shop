import 'package:nayax_shop/features/products/models/product.dart';

enum ProductsStatus { initial, loading, success, failure }

enum PaginationStatus { idle, loading, failure }

enum CategoriesStatus { initial, loading, success, failure }

class ProductsState {
  static const allCategories = 'all';

  final ProductsStatus status;
  final PaginationStatus paginationStatus;
  final CategoriesStatus categoriesStatus;
  final List<Product> products;
  final int nextSkip;
  final int? total;
  final bool hasMore;
  final List<String> categories;
  final String selectedCategory;
  final String? errorMessage;
  final String? errorMessageLoadingMore;
  final String? errorMessageLoadingCategories;

  bool get isLoading => status == ProductsStatus.loading;
  bool get isLoadingMore => paginationStatus == PaginationStatus.loading;
  bool get isLoadingCategories => categoriesStatus == CategoriesStatus.loading;

  ProductsState({
    ProductsStatus status = ProductsStatus.initial,
    PaginationStatus paginationStatus = PaginationStatus.idle,
    CategoriesStatus categoriesStatus = CategoriesStatus.initial,
    List<Product> products = const [],
    int nextSkip = 0,
    int? total,
    bool hasMore = false,
    List<String> categories = const [],
    String selectedCategory = allCategories,
    String? errorMessage,
    String? errorMessageLoadingMore,
    String? errorMessageLoadingCategories,
  }) : this._(
         status: status,
         paginationStatus: paginationStatus,
         categoriesStatus: categoriesStatus,
         products: List.unmodifiable(products),
         nextSkip: nextSkip,
         total: total,
         hasMore: hasMore,
         categories: List.unmodifiable(categories),
         selectedCategory: selectedCategory,
         errorMessage: errorMessage,
         errorMessageLoadingMore: errorMessageLoadingMore,
         errorMessageLoadingCategories: errorMessageLoadingCategories,
       );

  const ProductsState._({
    required this.status,
    required this.paginationStatus,
    required this.categoriesStatus,
    required this.products,
    required this.nextSkip,
    required this.total,
    required this.hasMore,
    required this.categories,
    required this.selectedCategory,
    required this.errorMessage,
    required this.errorMessageLoadingMore,
    required this.errorMessageLoadingCategories,
  });

  // Omita a função para manter a mensagem ou passe () => null para limpá-la.
  ProductsState copyWith({
    ProductsStatus? status,
    PaginationStatus? paginationStatus,
    CategoriesStatus? categoriesStatus,
    List<Product>? products,
    int? nextSkip,
    int? Function()? total,
    bool? hasMore,
    List<String>? categories,
    String? selectedCategory,
    String? Function()? errorMessage,
    String? Function()? errorMessageLoadingMore,
    String? Function()? errorMessageLoadingCategories,
  }) {
    return ProductsState._(
      status: status ?? this.status,
      paginationStatus: paginationStatus ?? this.paginationStatus,
      categoriesStatus: categoriesStatus ?? this.categoriesStatus,
      products: products == null ? this.products : List.unmodifiable(products),
      nextSkip: nextSkip ?? this.nextSkip,
      total: total == null ? this.total : total(),
      hasMore: hasMore ?? this.hasMore,
      categories: categories == null
          ? this.categories
          : List.unmodifiable(categories),
      selectedCategory: selectedCategory ?? this.selectedCategory,
      errorMessage: errorMessage == null ? this.errorMessage : errorMessage(),
      errorMessageLoadingMore: errorMessageLoadingMore == null
          ? this.errorMessageLoadingMore
          : errorMessageLoadingMore(),
      errorMessageLoadingCategories: errorMessageLoadingCategories == null
          ? this.errorMessageLoadingCategories
          : errorMessageLoadingCategories(),
    );
  }
}
