import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nayax_shop/core/errors/error_response.dart';
import 'package:nayax_shop/features/auth/models/user.dart';
import 'package:nayax_shop/features/products/cubits/products_state.dart';
import 'package:nayax_shop/features/products/repositories/products_repository.dart';

class ProductsCubit extends Cubit<ProductsState> {
  static const _pageSize = 20;

  final ProductsRepository _repository;
  final User user;
  int _listingVersion = 0;

  ProductsCubit({required ProductsRepository repository, required this.user})
    : _repository = repository,
      super(ProductsState());

  Future<void> loadProducts() async {
    if (isClosed || state.isLoading) return;
    await _loadFirstPage(state.selectedCategory);
  }

  Future<void> applyCategory(String category) async {
    if (isClosed || category == state.selectedCategory) return;
    await _loadFirstPage(category);
  }

  Future<void> _loadFirstPage(String category) async {
    final version = ++_listingVersion;
    emit(
      state.copyWith(
        status: ProductsStatus.loading,
        paginationStatus: PaginationStatus.idle,
        selectedCategory: category,
        products: const [],
        nextSkip: 0,
        total: () => null,
        hasMore: false,
        errorMessage: () => null,
        errorMessageLoadingMore: () => null,
      ),
    );

    try {
      final page = await _repository.getProducts(
        skip: 0,
        limit: _pageSize,
        category: _repositoryCategory(category),
      );

      if (!_isCurrentListing(version)) return;

      emit(
        state.copyWith(
          status: ProductsStatus.success,
          products: page.items,
          nextSkip: page.nextSkip,
          total: () => page.total,
          hasMore: page.hasMore,
        ),
      );
    } catch (error) {
      if (!_isCurrentListing(version)) return;

      emit(
        state.copyWith(
          status: ProductsStatus.failure,
          errorMessage: () => _errorMessage(error),
        ),
      );
    }
  }

  Future<void> loadMoreProducts() => _loadNextPage(PaginationStatus.idle);

  Future<void> retryLoadMoreProducts() =>
      _loadNextPage(PaginationStatus.failure);

  Future<void> _loadNextPage(PaginationStatus expectedStatus) async {
    if (isClosed ||
        state.status != ProductsStatus.success ||
        state.paginationStatus != expectedStatus ||
        !state.hasMore) {
      return;
    }

    final version = _listingVersion;
    final skip = state.nextSkip;
    final category = _repositoryCategory(state.selectedCategory);
    emit(
      state.copyWith(
        paginationStatus: PaginationStatus.loading,
        errorMessageLoadingMore: () => null,
      ),
    );

    try {
      final page = await _repository.getProducts(
        skip: skip,
        limit: _pageSize,
        category: category,
      );

      if (!_isCurrentListing(version)) return;

      final nextSkip = page.nextSkip;
      final hasMore = page.hasMore && nextSkip > skip;
      emit(
        state.copyWith(
          paginationStatus: PaginationStatus.idle,
          products: page.items.isEmpty
              ? null
              : [...state.products, ...page.items],
          total: () => page.total,
          nextSkip: nextSkip,
          hasMore: hasMore,
        ),
      );
    } catch (error) {
      if (!_isCurrentListing(version)) return;

      emit(
        state.copyWith(
          paginationStatus: PaginationStatus.failure,
          errorMessageLoadingMore: () => _errorMessage(error),
        ),
      );
    }
  }

  Future<void> loadCategories() async {
    if (isClosed ||
        state.isLoadingCategories ||
        state.categoriesStatus == CategoriesStatus.success) {
      return;
    }

    emit(
      state.copyWith(
        categoriesStatus: CategoriesStatus.loading,
        errorMessageLoadingCategories: () => null,
      ),
    );

    try {
      final categories = await _repository.getCategories();

      if (isClosed) return;

      emit(
        state.copyWith(
          categoriesStatus: CategoriesStatus.success,
          categories: categories,
        ),
      );
    } catch (error) {
      if (isClosed) return;

      emit(
        state.copyWith(
          categoriesStatus: CategoriesStatus.failure,
          errorMessageLoadingCategories: () => _errorMessage(error),
        ),
      );
    }
  }

  bool _isCurrentListing(int version) =>
      !isClosed && version == _listingVersion;

  String? _repositoryCategory(String category) =>
      category == ProductsState.allCategories ? null : category;

  String _errorMessage(Object error) =>
      (error is ErrorResponse ? error : ErrorResponse.unknownError()).message;
}
