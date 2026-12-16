import '../../models/product_model.dart';

/// Events accepted by the CartBloc.
abstract class CartEvent {
  const CartEvent();
}

/// Adds one product, or bumps the quantity when it is already in the cart.
class AddToCart extends CartEvent {
  const AddToCart(this.product);

  final ProductModel product;
}

/// Removes a whole line.
class RemoveFromCart extends CartEvent {
  const RemoveFromCart(this.productId);

  final int productId;
}

/// Empties the cart (used after checkout in a later sprint).
class ClearCart extends CartEvent {
  const ClearCart();
}
