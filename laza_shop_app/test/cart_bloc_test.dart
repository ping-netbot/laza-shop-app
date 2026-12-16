import 'package:flutter_test/flutter_test.dart';
import 'package:laza_shop_app/blocs/cart/cart_bloc.dart';
import 'package:laza_shop_app/blocs/cart/cart_event.dart';
import 'package:laza_shop_app/models/product_model.dart';

const ProductModel _product = ProductModel(
  id: 1,
  title: 'Backpack',
  price: 109.95,
  description: '',
  category: 'men clothing',
  imageUrl: '',
  rating: 3.9,
);

void main() {
  group('CartBloc', () {
    test('starts empty', () {
      expect(CartBloc().state.isEmpty, isTrue);
      expect(CartBloc().state.total, 0);
    });

    test('adding a product sets the total', () async {
      final CartBloc bloc = CartBloc();
      bloc.add(const AddToCart(_product));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.itemCount, 1);
      expect(bloc.state.total, 109.95);
    });

    test('adding twice keeps one line with quantity two', () async {
      final CartBloc bloc = CartBloc();
      bloc.add(const AddToCart(_product));
      bloc.add(const AddToCart(_product));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.items.length, 1);
      expect(bloc.state.itemCount, 2);
      expect(bloc.state.total, 219.9);
    });

    test('removing the only line empties the cart', () async {
      final CartBloc bloc = CartBloc();
      bloc.add(const AddToCart(_product));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const RemoveFromCart(1));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.isEmpty, isTrue);
      expect(bloc.state.total, 0);
    });
  });
}
