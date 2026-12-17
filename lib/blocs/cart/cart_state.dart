import '../../models/cart_item_model.dart';

/// The cart contents and the totals derived from them.
class CartState {
  const CartState({this.items = const <CartItemModel>[]});

  final List<CartItemModel> items;

  bool get isEmpty => items.isEmpty;

  int get itemCount =>
      items.fold<int>(0, (int sum, CartItemModel item) => sum + item.quantity);

  /// Recomputed from the items on every read, so the total can never drift
  /// away from what the shopper sees in the list.
  double get total => items.fold<double>(
    0,
    (double sum, CartItemModel item) => sum + item.lineTotal,
  );
}
