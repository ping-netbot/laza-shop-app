/// Why a product request failed, in terms the UI can translate.
enum ProductError { network, timeout, server, empty }

class ProductException implements Exception {
  const ProductException(this.error, {this.details});

  final ProductError error;
  final String? details;

  @override
  String toString() => 'ProductException($error)';
}
