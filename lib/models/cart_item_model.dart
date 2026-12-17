import 'product_model.dart';

/// A product in the cart plus how many of it the shopper wants.
class CartItemModel {
  const CartItemModel({required this.product, this.quantity = 1});

  final ProductModel product;
  final int quantity;

  double get lineTotal => product.price * quantity;

  CartItemModel copyWith({int? quantity}) =>
      CartItemModel(product: product, quantity: quantity ?? this.quantity);
}
