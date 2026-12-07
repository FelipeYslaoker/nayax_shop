import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nayax_shop/core/errors/error_response.dart';
import 'package:nayax_shop/features/products/repositories/products_repository_impl.dart';

import '../../../helpers/fixture.dart';

class MockDio extends Mock implements Dio {}

void main() {
  group('ProductsRepository', () {
    const productsPath = '/products';
    const categoriesPath = '/products/category-list';
    const sortBy = 'title';
    const order = 'asc';

    late ProductsRepositoryImpl repository;
    late MockDio dio;

    setUp(() {
      dio = MockDio();
      repository = ProductsRepositoryImpl(dio: dio);
    });

    test('should return the first page of paginated products', () async {
      // Arrange
      const limit = 20;
      const skip = 0;
      const queryParameters = {
        'limit': limit,
        'skip': skip,
        'sortBy': sortBy,
        'order': order,
      };
      const imagePath =
          'https://cdn.dummyjson.com/product-images/vehicle/300-touring';
      final data = jsonDecode(fixture('products/get_products.json'));

      when(
        () => dio.get(productsPath, queryParameters: queryParameters),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: productsPath),
          statusCode: 200,
          data: data,
        ),
      );

      // Act
      final page = await repository.getProducts(skip: skip, limit: limit);

      // Assert
      expect(page.total, 194);
      expect(page.skip, skip);
      expect(page.limit, limit);
      expect(page.hasMore, isTrue);

      expect(page.items, hasLength(20));
      final product = page.items.first;
      expect(product.id, 167);
      expect(product.title, '300 Touring');
      expect(product.price, 28999.99);
      expect(product.thumbnail, '$imagePath/thumbnail.webp');
      expect(product.images, [
        '$imagePath/1.webp',
        '$imagePath/2.webp',
        '$imagePath/3.webp',
        '$imagePath/4.webp',
        '$imagePath/5.webp',
        '$imagePath/6.webp',
      ]);

      verify(
        () => dio.get(productsPath, queryParameters: queryParameters),
      ).called(1);
    });

    test('should return a subsequent page of paginated products', () async {
      // Arrange
      const limit = 2;
      const skip = 17;
      const queryParameters = {
        'limit': limit,
        'skip': skip,
        'sortBy': sortBy,
        'order': order,
      };
      final data = jsonDecode(
        fixture('products/get_products_subsequent_page.json'),
      );

      when(
        () => dio.get(productsPath, queryParameters: queryParameters),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: productsPath),
          statusCode: 200,
          data: data,
        ),
      );

      // Act
      final page = await repository.getProducts(skip: skip, limit: limit);

      // Assert
      expect(page.total, 194);
      expect(page.skip, skip);
      expect(page.limit, limit);
      expect(page.nextSkip, 19);

      expect(page.items, hasLength(2));
      expect(page.items[0].id, 138);
      expect(page.items[1].id, 139);

      verify(
        () => dio.get(productsPath, queryParameters: queryParameters),
      ).called(1);
    });

    test(
      'should return paginated products for the requested category',
      () async {
        // Arrange
        const category = 'sports-accessories';
        const path = '$productsPath/category/$category';
        const limit = 2;
        const skip = 1;
        const queryParameters = {
          'limit': limit,
          'skip': skip,
          'sortBy': sortBy,
          'order': order,
        };
        final data = jsonDecode(
          fixture('products/get_products_by_category.json'),
        );

        when(() => dio.get(path, queryParameters: queryParameters)).thenAnswer(
          (_) async => Response(
            requestOptions: RequestOptions(path: path),
            statusCode: 200,
            data: data,
          ),
        );

        // Act
        final page = await repository.getProducts(
          skip: skip,
          limit: limit,
          category: category,
        );

        // Assert
        expect(page.total, 17);
        expect(page.skip, skip);
        expect(page.limit, limit);

        expect(page.items, hasLength(2));
        expect(page.items[0].id, 138);
        expect(page.items[1].id, 139);

        verify(() => dio.get(path, queryParameters: queryParameters)).called(1);
      },
    );

    test('should return the category list', () async {
      // Arrange
      final data = jsonDecode(fixture('products/get_categories.json'));

      when(() => dio.get(categoriesPath)).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: categoriesPath),
          statusCode: 200,
          data: data,
        ),
      );

      // Act
      final categories = await repository.getCategories();

      // Assert
      expect(categories, ['furniture', 'groceries', 'sports-accessories']);

      verify(() => dio.get(categoriesPath)).called(1);
    });

    test(
      'should throw an ErrorResponse with the API message on HTTP failure',
      () async {
        // Arrange
        final requestOptions = RequestOptions(path: categoriesPath);

        when(() => dio.get(categoriesPath)).thenAnswer(
          (_) async => throw DioException(
            requestOptions: requestOptions,
            type: DioExceptionType.badResponse,
            response: Response(
              requestOptions: requestOptions,
              statusCode: 503,
              data: {'message': 'Categories are temporarily unavailable'},
            ),
          ),
        );

        // Act
        final result = repository.getCategories();

        // Assert
        await expectLater(
          result,
          throwsA(
            isA<ErrorResponse>().having(
              (error) => error.message,
              'message',
              'Categories are temporarily unavailable',
            ),
          ),
        );
      },
    );

    test(
      'should throw an ErrorResponse on a connection failure without a response',
      () async {
        // Arrange
        const limit = 20;
        const skip = 0;
        const queryParameters = {
          'limit': limit,
          'skip': skip,
          'sortBy': sortBy,
          'order': order,
        };

        when(
          () => dio.get(productsPath, queryParameters: queryParameters),
        ).thenAnswer(
          (_) async => throw DioException(
            requestOptions: RequestOptions(path: productsPath),
            type: DioExceptionType.connectionError,
          ),
        );

        // Act
        final result = repository.getProducts(skip: skip, limit: limit);

        // Assert
        await expectLater(
          result,
          throwsA(
            isA<ErrorResponse>().having(
              (error) => error.message,
              'message',
              'Could not connect to the server. Check your connection and try again.',
            ),
          ),
        );
      },
    );
  });
}
