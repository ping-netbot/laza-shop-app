import '../../models/product_model.dart';
import '../../services/product_exception.dart';

/// Where the product list currently stands.
enum ProductStatus { initial, loading, loaded, error }

class ProductState {
  const ProductState({
    this.status = ProductStatus.initial,
    this.products = const <ProductModel>[],
    this.error,
    this.isFromCache = false,
  });

  final ProductStatus status;
  final List<ProductModel> products;

  /// Set when the last load failed, so the UI can pick the right sentence.
  final ProductError? error;

  /// True when the list came from shared_preferences instead of the API.
  final bool isFromCache;

  /// The first three products fill the home banner.
  List<ProductModel> get featured => products.take(3).toList(growable: false);

  ProductState copyWith({
    ProductStatus? status,
    List<ProductModel>? products,
    ProductError? error,
    bool? isFromCache,
    bool clearError = false,
  }) {
    return ProductState(
      status: status ?? this.status,
      products: products ?? this.products,
      error: clearError ? null : (error ?? this.error),
      isFromCache: isFromCache ?? this.isFromCache,
    );
  }
}
