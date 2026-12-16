import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../blocs/cart/cart_bloc.dart';
import '../blocs/cart/cart_event.dart';
import '../blocs/cart/cart_state.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/cart_item_model.dart';
import '../utils/app_routes.dart';
import '../widgets/cart_item_tile.dart';

/// The cart, driven entirely by CartBloc state.
///
/// Two widgets wrap the body on purpose, which is the split the brief asks for:
/// BlocBuilder paints the list and the total from the current state, and
/// BlocListener reacts to a change once (the SnackBar when the last item is
/// removed). Keeping them apart means a rebuild never repeats a side effect.
class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  /// The count before the latest change, so the listener can tell a cart that
  /// just became empty from one that was empty when the screen opened.
  int _lastItemCount = 0;

  @override
  void initState() {
    super.initState();
    _lastItemCount = context.read<CartBloc>().state.itemCount;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.cart)),
      body: BlocListener<CartBloc, CartState>(
        listener: (BuildContext context, CartState state) =>
            _onCartChanged(context, state, l10n),
        child: BlocBuilder<CartBloc, CartState>(
          builder: (BuildContext context, CartState state) {
            if (state.isEmpty) {
              return _buildEmpty(context, l10n);
            }
            return _buildList(context, state, l10n);
          },
        ),
      ),
    );
  }

  Widget _buildEmpty(BuildContext context, AppLocalizations l10n) {
    final ThemeData theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(
              Icons.shopping_cart_outlined,
              size: 64,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 14),
            Text(l10n.cartEmptyTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(
              l10n.cartEmptyHint,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 18),
            OutlinedButton(
              onPressed: () =>
                  Navigator.of(context).pushReplacementNamed(AppRoutes.home),
              child: Text(l10n.continueShopping),
            ),
          ],
        ),
      ),
    );
  }

  /// The remove button dispatches one event; the list and the total redraw
  /// because CartBloc emits a new state, not because anything here mutates a list.
  Widget _buildList(
    BuildContext context,
    CartState state,
    AppLocalizations l10n,
  ) {
    final NumberFormat currency = NumberFormat.currency(symbol: r'$');
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Text(
          l10n.cartCount(state.itemCount),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        ...state.items.map(
          (CartItemModel item) => CartItemTile(
            item: item,
            removeLabel: l10n.remove,
            onRemove: () =>
                context.read<CartBloc>().add(RemoveFromCart(item.product.id)),
          ),
        ),
        _buildTotal(context, state, l10n, currency),
      ],
    );
  }

  Widget _buildTotal(
    BuildContext context,
    CartState state,
    AppLocalizations l10n,
    NumberFormat currency,
  ) {
    final ThemeData theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(
              l10n.total,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              currency.format(state.total),
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Side effects only: no widget is built here.
  void _onCartChanged(
    BuildContext context,
    CartState state,
    AppLocalizations l10n,
  ) {
    if (state.isEmpty && _lastItemCount > 0) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.cartBecameEmpty)));
    }
    _lastItemCount = state.itemCount;
  }
}
