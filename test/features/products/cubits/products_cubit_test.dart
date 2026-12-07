import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nayax_shop/core/errors/error_response.dart';
import 'package:nayax_shop/core/models/paginated_response.dart';
import 'package:nayax_shop/features/auth/models/user.dart';
import 'package:nayax_shop/features/products/cubits/products_cubit.dart';
import 'package:nayax_shop/features/products/cubits/products_state.dart';
import 'package:nayax_shop/features/products/models/product.dart';
import 'package:nayax_shop/features/products/repositories/products_repository.dart';

class MockProductsRepository extends Mock implements ProductsRepository {}

void main() {
  group('ProductsCubit', () {
    const pageSize = 20;

    const user = User(
      id: 1,
      username: 'emilys',
      email: 'emilys@example.com',
      firstName: 'Emily',
      lastName: 'Silva',
      gender: 'female',
      profileImage: 'https://example.com/image.jpg',
    );

    const lipstick = Product(
      id: 1,
      title: 'Lipstick',
      price: 9.99,
      thumbnail: 'https://example.com/lipstick.jpg',
      images: [],
    );

    const mascara = Product(
      id: 2,
      title: 'Mascara',
      price: 12.99,
      thumbnail: 'https://example.com/mascara.jpg',
      images: [],
    );

    const chair = Product(
      id: 3,
      title: 'Chair',
      price: 49.99,
      thumbnail: 'https://example.com/chair.jpg',
      images: [],
    );

    late ProductsRepository repository;
    late ProductsCubit cubit;

    setUp(() {
      repository = MockProductsRepository();
      cubit = ProductsCubit(repository: repository, user: user);
    });

    tearDown(() async {
      if (!cubit.isClosed) {
        await cubit.close();
      }
    });

    PaginatedResponse<Product> createPage(
      List<Product> products, {
      required int total,
      int skip = 0,
    }) {
      return PaginatedResponse(
        items: products,
        total: total,
        skip: skip,
        limit: pageSize,
      );
    }

    Future<void> loadFirstPage() async {
      when(
        () => repository.getProducts(skip: 0, limit: pageSize),
      ).thenAnswer((_) async => createPage([lipstick], total: 2));

      await cubit.loadProducts();
    }

    group('loadProducts', () {
      test('should load the first page successfully', () async {
        // Arrange
        final products = [lipstick, mascara];

        when(
          () => repository.getProducts(skip: 0, limit: pageSize),
        ).thenAnswer((_) async => createPage(products, total: 3));

        final states = <ProductsState>[];
        addTearDown(cubit.stream.listen(states.add).cancel);

        // Act
        await cubit.loadProducts();
        await pumpEventQueue(times: 1);

        // Assert
        expect(states.map((state) => state.status), [
          ProductsStatus.loading,
          ProductsStatus.success,
        ]);

        expect(cubit.state.products, products);
        expect(cubit.state.total, 3);
        expect(cubit.state.nextSkip, 2);
        expect(cubit.state.hasMore, isTrue);

        verify(
          () => repository.getProducts(skip: 0, limit: pageSize),
        ).called(1);
      });

      test('should allow retrying after a loading failure', () async {
        // Arrange
        const error = ErrorResponse(message: 'Products unavailable');

        when(
          () => repository.getProducts(skip: 0, limit: pageSize),
        ).thenAnswer((_) async => throw error);

        final states = <ProductsState>[];
        addTearDown(cubit.stream.listen(states.add).cancel);

        // Act
        await cubit.loadProducts();

        when(
          () => repository.getProducts(skip: 0, limit: pageSize),
        ).thenAnswer((_) async => createPage([lipstick], total: 1));

        await cubit.loadProducts();
        await pumpEventQueue(times: 1);

        // Assert
        expect(states.map((state) => state.status), [
          ProductsStatus.loading,
          ProductsStatus.failure,
          ProductsStatus.loading,
          ProductsStatus.success,
        ]);

        expect(states[1].errorMessage, error.message);
        expect(states[2].errorMessage, isNull);
        expect(cubit.state.products, [lipstick]);

        verify(
          () => repository.getProducts(skip: 0, limit: pageSize),
        ).called(2);
      });

      test('should not load products while already loading', () async {
        // Arrange
        final completer = Completer<PaginatedResponse<Product>>();

        when(
          () => repository.getProducts(skip: 0, limit: pageSize),
        ).thenAnswer((_) => completer.future);

        final operation = cubit.loadProducts();

        // Act
        final duplicate = cubit.loadProducts();

        completer.complete(createPage([lipstick], total: 1));

        await Future.wait([operation, duplicate]);

        // Assert
        verify(
          () => repository.getProducts(skip: 0, limit: pageSize),
        ).called(1);

        verifyNoMoreInteractions(repository);
      });
    });

    group('applyCategory', () {
      test('should reset the listing when applying a category', () async {
        // Arrange
        await loadFirstPage();

        const category = 'furniture';
        final completer = Completer<PaginatedResponse<Product>>();

        when(
          () => repository.getProducts(
            skip: 0,
            limit: pageSize,
            category: category,
          ),
        ).thenAnswer((_) => completer.future);

        // Act
        final operation = cubit.applyCategory(category);
        final loadingState = cubit.state;

        completer.complete(createPage([chair], total: 1));

        await operation;

        // Assert
        expect(loadingState.status, ProductsStatus.loading);
        expect(loadingState.selectedCategory, category);
        expect(loadingState.products, isEmpty);
        expect(loadingState.nextSkip, 0);
        expect(loadingState.total, isNull);
        expect(loadingState.hasMore, isFalse);
        expect(loadingState.paginationStatus, PaginationStatus.idle);

        expect(cubit.state.status, ProductsStatus.success);
        expect(cubit.state.products, [chair]);

        verify(
          () => repository.getProducts(
            skip: 0,
            limit: pageSize,
            category: category,
          ),
        ).called(1);
      });

      test(
        'should load unfiltered products when removing the filter',
        () async {
          // Arrange
          const category = 'furniture';

          when(
            () => repository.getProducts(
              skip: 0,
              limit: pageSize,
              category: category,
            ),
          ).thenAnswer((_) async => createPage([chair], total: 1));

          await cubit.applyCategory(category);

          when(
            () => repository.getProducts(skip: 0, limit: pageSize),
          ).thenAnswer((_) async => createPage([lipstick, chair], total: 2));

          // Act
          await cubit.applyCategory(ProductsState.allCategories);

          // Assert
          expect(cubit.state.selectedCategory, ProductsState.allCategories);
          expect(cubit.state.products, [lipstick, chair]);

          verify(
            () => repository.getProducts(
              skip: 0,
              limit: pageSize,
              category: null,
            ),
          ).called(1);
        },
      );
    });

    group('pagination', () {
      test('should append products when loading more', () async {
        // Arrange
        await loadFirstPage();

        final previousProducts = cubit.state.products;

        when(
          () => repository.getProducts(skip: 1, limit: pageSize),
        ).thenAnswer((_) async => createPage([mascara], total: 3, skip: 1));

        final states = <ProductsState>[];
        addTearDown(cubit.stream.listen(states.add).cancel);

        // Act
        await cubit.loadMoreProducts();
        await pumpEventQueue(times: 1);

        // Assert
        expect(states.map((state) => state.paginationStatus), [
          PaginationStatus.loading,
          PaginationStatus.idle,
        ]);

        expect(cubit.state.products, [lipstick, mascara]);
        expect(previousProducts, [lipstick]);
        expect(cubit.state.nextSkip, 2);
        expect(cubit.state.total, 3);

        verify(
          () => repository.getProducts(skip: 1, limit: pageSize),
        ).called(1);
      });

      test('should not load more products while already loading', () async {
        // Arrange
        await loadFirstPage();

        final completer = Completer<PaginatedResponse<Product>>();

        when(
          () => repository.getProducts(skip: 1, limit: pageSize),
        ).thenAnswer((_) => completer.future);

        final operation = cubit.loadMoreProducts();

        // Act
        final duplicate = cubit.loadMoreProducts();

        completer.complete(createPage([mascara], total: 2, skip: 1));

        await Future.wait([operation, duplicate]);

        // Assert
        verify(
          () => repository.getProducts(skip: 1, limit: pageSize),
        ).called(1);
      });

      test('should not paginate when there are no more products', () async {
        // Arrange
        when(
          () => repository.getProducts(skip: 0, limit: pageSize),
        ).thenAnswer((_) async => createPage([lipstick], total: 1));

        await cubit.loadProducts();

        verify(
          () => repository.getProducts(skip: 0, limit: pageSize),
        ).called(1);

        // Act
        await cubit.loadMoreProducts();

        // Assert
        expect(cubit.state.paginationStatus, PaginationStatus.idle);
        verifyNoMoreInteractions(repository);
      });

      test('should preserve the listing when pagination fails', () async {
        // Arrange
        await loadFirstPage();

        const error = ErrorResponse(message: 'Could not load more products');

        when(
          () => repository.getProducts(skip: 1, limit: pageSize),
        ).thenAnswer((_) async => throw error);

        final states = <ProductsState>[];
        addTearDown(cubit.stream.listen(states.add).cancel);

        // Act
        await cubit.loadMoreProducts();
        await cubit.loadMoreProducts();
        await pumpEventQueue(times: 1);

        // Assert
        expect(states.map((state) => state.paginationStatus), [
          PaginationStatus.loading,
          PaginationStatus.failure,
        ]);

        expect(cubit.state.status, ProductsStatus.success);
        expect(cubit.state.products, [lipstick]);
        expect(cubit.state.nextSkip, 1);
        expect(cubit.state.total, 2);
        expect(cubit.state.hasMore, isTrue);
        expect(cubit.state.errorMessageLoadingMore, error.message);

        verify(
          () => repository.getProducts(skip: 1, limit: pageSize),
        ).called(1);
      });

      test('should retry pagination using the same offset', () async {
        // Arrange
        const category = 'beauty';

        when(
          () => repository.getProducts(
            skip: 0,
            limit: pageSize,
            category: category,
          ),
        ).thenAnswer((_) async => createPage([lipstick], total: 2));

        await cubit.applyCategory(category);

        when(
          () => repository.getProducts(
            skip: 1,
            limit: pageSize,
            category: category,
          ),
        ).thenAnswer(
          (_) async => throw const ErrorResponse(message: 'Pagination failed'),
        );

        await cubit.loadMoreProducts();

        when(
          () => repository.getProducts(
            skip: 1,
            limit: pageSize,
            category: category,
          ),
        ).thenAnswer((_) async => createPage([mascara], total: 2, skip: 1));

        final states = <ProductsState>[];
        addTearDown(cubit.stream.listen(states.add).cancel);

        // Act
        await cubit.retryLoadMoreProducts();
        await pumpEventQueue(times: 1);

        // Assert
        expect(states.map((state) => state.paginationStatus), [
          PaginationStatus.loading,
          PaginationStatus.idle,
        ]);

        expect(states.first.errorMessageLoadingMore, isNull);
        expect(cubit.state.products, [lipstick, mascara]);
        expect(cubit.state.hasMore, isFalse);

        verify(
          () => repository.getProducts(
            skip: 1,
            limit: pageSize,
            category: category,
          ),
        ).called(2);
      });
    });

    group('loadCategories', () {
      test('should load and cache categories', () async {
        // Arrange
        const categories = ['beauty', 'furniture'];

        when(
          () => repository.getCategories(),
        ).thenAnswer((_) async => categories);

        final states = <ProductsState>[];
        addTearDown(cubit.stream.listen(states.add).cancel);

        // Act
        await cubit.loadCategories();
        await cubit.loadCategories();
        await pumpEventQueue(times: 1);

        // Assert
        expect(states.map((state) => state.categoriesStatus), [
          CategoriesStatus.loading,
          CategoriesStatus.success,
        ]);

        expect(cubit.state.categories, categories);

        verify(() => repository.getCategories()).called(1);
      });

      test('should allow retrying after a category loading failure', () async {
        // Arrange
        const error = ErrorResponse(message: 'Categories unavailable');

        when(
          () => repository.getCategories(),
        ).thenAnswer((_) async => throw error);

        final states = <ProductsState>[];
        addTearDown(cubit.stream.listen(states.add).cancel);

        // Act
        await cubit.loadCategories();

        when(
          () => repository.getCategories(),
        ).thenAnswer((_) async => ['beauty']);

        await cubit.loadCategories();
        await pumpEventQueue(times: 1);

        // Assert
        expect(states.map((state) => state.categoriesStatus), [
          CategoriesStatus.loading,
          CategoriesStatus.failure,
          CategoriesStatus.loading,
          CategoriesStatus.success,
        ]);

        expect(states[1].errorMessageLoadingCategories, error.message);
        expect(states[2].errorMessageLoadingCategories, isNull);
        expect(cubit.state.categories, ['beauty']);

        verify(() => repository.getCategories()).called(2);
      });
    });

    group('concurrency', () {
      test(
        'should preserve the latest listing when switching categories',
        () async {
          // Arrange
          final firstResponse = Completer<PaginatedResponse<Product>>();
          final secondResponse = Completer<PaginatedResponse<Product>>();
          final latestResponse = Completer<PaginatedResponse<Product>>();

          when(
            () => repository.getProducts(
              skip: 0,
              limit: pageSize,
              category: 'beauty',
            ),
          ).thenAnswer((_) => firstResponse.future);

          when(
            () => repository.getProducts(
              skip: 0,
              limit: pageSize,
              category: 'furniture',
            ),
          ).thenAnswer((_) => secondResponse.future);

          final firstOperation = cubit.applyCategory('beauty');
          final secondOperation = cubit.applyCategory('furniture');

          when(
            () => repository.getProducts(
              skip: 0,
              limit: pageSize,
              category: 'beauty',
            ),
          ).thenAnswer((_) => latestResponse.future);

          // Act
          final latestOperation = cubit.applyCategory('beauty');

          latestResponse.complete(createPage([mascara], total: 1));
          await latestOperation;

          firstResponse.complete(createPage([lipstick], total: 1));
          secondResponse.complete(createPage([chair], total: 1));

          await Future.wait([firstOperation, secondOperation]);

          // Assert
          expect(cubit.state.status, ProductsStatus.success);
          expect(cubit.state.selectedCategory, 'beauty');
          expect(cubit.state.products, [mascara]);

          verify(
            () => repository.getProducts(
              skip: 0,
              limit: pageSize,
              category: 'beauty',
            ),
          ).called(2);

          verify(
            () => repository.getProducts(
              skip: 0,
              limit: pageSize,
              category: 'furniture',
            ),
          ).called(1);
        },
      );

      test(
        'should ignore previous loading failures after changing category',
        () async {
          // Arrange
          final completer = Completer<PaginatedResponse<Product>>();

          when(
            () => repository.getProducts(skip: 0, limit: pageSize),
          ).thenAnswer((_) => completer.future);

          when(
            () => repository.getProducts(
              skip: 0,
              limit: pageSize,
              category: 'furniture',
            ),
          ).thenAnswer((_) async => createPage([chair], total: 1));

          final operation = cubit.loadProducts();

          // Act
          await cubit.applyCategory('furniture');

          completer.completeError(
            const ErrorResponse(message: 'Previous loading failed'),
          );

          await operation;

          // Assert
          expect(cubit.state.status, ProductsStatus.success);
          expect(cubit.state.products, [chair]);
          expect(cubit.state.errorMessage, isNull);
        },
      );

      test(
        'should ignore previous pagination results after changing category',
        () async {
          // Arrange
          await loadFirstPage();

          final completer = Completer<PaginatedResponse<Product>>();

          when(
            () => repository.getProducts(skip: 1, limit: pageSize),
          ).thenAnswer((_) => completer.future);

          when(
            () => repository.getProducts(
              skip: 0,
              limit: pageSize,
              category: 'furniture',
            ),
          ).thenAnswer((_) async => createPage([chair], total: 1));

          final operation = cubit.loadMoreProducts();

          // Act
          await cubit.applyCategory('furniture');

          completer.complete(createPage([mascara], total: 3, skip: 1));

          await operation;

          // Assert
          expect(cubit.state.products, [chair]);
          expect(cubit.state.nextSkip, 1);
          expect(cubit.state.total, 1);
          expect(cubit.state.hasMore, isFalse);
          expect(cubit.state.paginationStatus, PaginationStatus.idle);
        },
      );

      test(
        'should ignore previous pagination failures after changing category',
        () async {
          // Arrange
          await loadFirstPage();

          final completer = Completer<PaginatedResponse<Product>>();

          when(
            () => repository.getProducts(skip: 1, limit: pageSize),
          ).thenAnswer((_) => completer.future);

          when(
            () => repository.getProducts(
              skip: 0,
              limit: pageSize,
              category: 'furniture',
            ),
          ).thenAnswer((_) async => createPage([chair], total: 1));

          final operation = cubit.loadMoreProducts();

          // Act
          await cubit.applyCategory('furniture');

          completer.completeError(
            const ErrorResponse(message: 'Previous pagination failed'),
          );

          await operation;

          // Assert
          expect(cubit.state.paginationStatus, PaginationStatus.idle);
          expect(cubit.state.errorMessageLoadingMore, isNull);
          expect(cubit.state.products, [chair]);
        },
      );

      test(
        'should preserve independently loaded products and categories',
        () async {
          // Arrange
          final completer = Completer<PaginatedResponse<Product>>();
          const categories = ['beauty', 'furniture'];

          when(
            () => repository.getProducts(skip: 0, limit: pageSize),
          ).thenAnswer((_) => completer.future);

          when(
            () => repository.getCategories(),
          ).thenAnswer((_) async => categories);

          final operation = cubit.loadProducts();

          // Act
          await cubit.loadCategories();
          final intermediateState = cubit.state;

          completer.complete(createPage([lipstick, chair], total: 2));

          await operation;

          // Assert
          expect(intermediateState.status, ProductsStatus.loading);
          expect(intermediateState.categoriesStatus, CategoriesStatus.success);
          expect(cubit.state.status, ProductsStatus.success);
          expect(cubit.state.categoriesStatus, CategoriesStatus.success);
          expect(cubit.state.products, [lipstick, chair]);
          expect(cubit.state.categories, categories);
        },
      );
    });

    group('lifecycle', () {
      test('should discard pending operations after closing', () async {
        // Arrange
        final completer = Completer<PaginatedResponse<Product>>();

        when(
          () => repository.getProducts(skip: 0, limit: pageSize),
        ).thenAnswer((_) => completer.future);

        final operation = cubit.loadProducts();

        // Act
        await cubit.close();

        completer.complete(createPage([lipstick], total: 1));

        await operation;

        // Assert
        expect(cubit.state.status, ProductsStatus.loading);
        expect(cubit.state.products, isEmpty);
      });
    });
  });
}
