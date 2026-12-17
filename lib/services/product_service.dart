import 'package:dio/dio.dart';

import '../models/product_model.dart';
import 'product_exception.dart';

/// Talks to fakestoreapi.com through Dio.
///
/// Every Dio failure is translated into a [ProductException] here, so no screen
/// sees a DioException and no exception escapes unhandled.
class ProductService {
  ProductService({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: 'https://fakestoreapi.com',
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 15),
              responseType: ResponseType.json,
            ),
          );

  final Dio _dio;

  Future<List<ProductModel>> fetchProducts() async {
    try {
      final Response<dynamic> response = await _dio.get<dynamic>('/products');
      final Object? data = response.data;
      if (data is! List<Object?>) {
        throw const ProductException(ProductError.server);
      }
      final List<ProductModel> products = data
          .whereType<Map<Object?, Object?>>()
          .map(
            (Map<Object?, Object?> item) =>
                ProductModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList(growable: false);
      if (products.isEmpty) {
        throw const ProductException(ProductError.empty);
      }
      return products;
    } on DioException catch (error) {
      throw ProductException(_map(error));
    }
  }

  ProductError _map(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return ProductError.timeout;
      case DioExceptionType.connectionError:
        return ProductError.network;
      case DioExceptionType.badResponse:
      case DioExceptionType.badCertificate:
      case DioExceptionType.cancel:
      case DioExceptionType.unknown:
        return ProductError.server;
    }
  }
}
