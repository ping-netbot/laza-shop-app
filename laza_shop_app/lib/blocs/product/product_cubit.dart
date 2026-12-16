import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/product_model.dart';
import '../../services/cache_helper.dart';
import '../../services/product_exception.dart';
import '../../services/product_service.dart';
import 'product_state.dart';

/// Fetches the products and keeps the cached copy in step.
///
/// Strategy: emit the cached list first so a restart shows the shop instantly,
/// then call the API and replace it. If the API fails while a cached list is on
/// screen the cached list stays with a notice; if nothing is cached the state
/// becomes an error with a retry.
class ProductCubit extends Cubit<ProductState> {
  ProductCubit({
    required ProductService productService,
    required CacheHelper cacheHelper,
  }) : _productService = productService,
       _cacheHelper = cacheHelper,
       super(const ProductState());

  final ProductService _productService;
  final CacheHelper _cacheHelper;

  Future<void> loadProducts() async {
    emit(state.copyWith(status: ProductStatus.loading, clearError: true));
    _emitCachedProducts();
    await _fetchFromApi();
  }

  Future<void> refresh() => _fetchFromApi();

  void _emitCachedProducts() {
    if (state.products.isNotEmpty) {
      return;
    }
    final List<ProductModel> cached = _cacheHelper.readProducts();
    if (cached.isEmpty) {
      return;
    }
    emit(
      state.copyWith(
        status: ProductStatus.loaded,
        products: cached,
        isFromCache: true,
      ),
    );
  }

  Future<void> _fetchFromApi() async {
    try {
      final List<ProductModel> products = await _productService.fetchProducts();
      await _cacheHelper.saveProducts(products);
      emit(
        state.copyWith(
          status: ProductStatus.loaded,
          products: products,
          isFromCache: false,
          clearError: true,
        ),
      );
    } on ProductException catch (error) {
      if (state.products.isNotEmpty) {
        emit(state.copyWith(status: ProductStatus.loaded, isFromCache: true));
        return;
      }
      emit(state.copyWith(status: ProductStatus.error, error: error.error));
    }
  }
}
