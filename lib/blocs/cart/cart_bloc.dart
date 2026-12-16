import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/cart_item_model.dart';
import 'cart_event.dart';
import 'cart_state.dart';

/// Holds the cart for the whole session.
///
/// The state is immutable: every handler builds a new list, which is what lets
/// BlocBuilder repaint the list and the total from one source of truth.
class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc() : super(const CartState()) {
    on<AddToCart>(_onAdd);
    on<RemoveFromCart>(_onRemove);
    on<ClearCart>(_onClear);
  }

  void _onAdd(AddToCart event, Emitter<CartState> emit) {
    final List<CartItemModel> items = List<CartItemModel>.of(state.items);
    final int index = items.indexWhere(
      (CartItemModel item) => item.product.id == event.product.id,
    );
    if (index >= 0) {
      final CartItemModel existing = items[index];
      items[index] = existing.copyWith(quantity: existing.quantity + 1);
    } else {
      items.add(CartItemModel(product: event.product));
    }
    emit(CartState(items: items));
  }

  void _onRemove(RemoveFromCart event, Emitter<CartState> emit) {
    emit(
      CartState(
        items: state.items
            .where((CartItemModel item) => item.product.id != event.productId)
            .toList(growable: false),
      ),
    );
  }

  void _onClear(ClearCart event, Emitter<CartState> emit) {
    emit(const CartState());
  }
}
