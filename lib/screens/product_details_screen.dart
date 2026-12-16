import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../blocs/cart/cart_bloc.dart';
import '../blocs/cart/cart_event.dart';
import '../blocs/cart/cart_state.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/product_model.dart';

/// Full product information with the add-to-cart action.
///
/// The product arrives through the navigation arguments rather than being fetched
/// again, so opening the details screen costs no network call.
///
/// BlocConsumer is the right tool here because this screen needs both halves of
/// the cart state: the builder redraws the count in the AppBar, and the listener
/// shows the "Item added to cart" SnackBar exactly once per addition.
class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({required this.product, super.key});

  final ProductModel product;

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  /// The cart count before the latest change, so the listener can tell an
  /// addition from any other cart change.
  int _lastCount = 0;

  @override
  void initState() {
    super.initState();
    _lastCount = context.read<CartBloc>().state.itemCount;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocConsumer<CartBloc, CartState>(
      listener: (BuildContext context, CartState state) =>
          _onCartChanged(context, state, l10n),
      builder: (BuildContext context, CartState state) {
        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.productDetails),
            actions: <Widget>[_buildCartAction(context, state, l10n)],
          ),
          body: _buildBody(context, l10n),
          bottomNavigationBar: _buildAddButton(context, l10n),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, AppLocalizations l10n) {
    final ProductModel product = widget.product;
    final ThemeData theme = Theme.of(context);
    final String price = NumberFormat.currency(symbol: r'$')
        .format(product.price);
    return ListView(
      padding: const EdgeInsets.all(18),
      children: <Widget>[
        SizedBox(
          height: 240,
          child: Center(
            child: Image.network(
              product.imageUrl,
              fit: BoxFit.contain,
              errorBuilder: _imageFallback,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          product.title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            Chip(label: Text(product.displayCategory)),
            const SizedBox(width: 8),
            Chip(label: Text(price)),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          l10n.description,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          product.description,
          style: theme.textTheme.bodyMedium?.copyWith(height: 1.6),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildCartAction(
    BuildContext context,
    CartState state,
    AppLocalizations l10n,
  ) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 12),
      child: Row(
        children: <Widget>[
          const Icon(Icons.shopping_cart_outlined, size: 20),
          const SizedBox(width: 4),
          Text(l10n.cartCount(state.itemCount)),
        ],
      ),
    );
  }

  Widget _buildAddButton(BuildContext context, AppLocalizations l10n) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: FilledButton.icon(
          onPressed: () =>
              context.read<CartBloc>().add(AddToCart(widget.product)),
          icon: const Icon(Icons.add_shopping_cart_rounded),
          label: Text(l10n.addToCart),
        ),
      ),
    );
  }

  /// Side effects only: the SnackBar fires when the count goes up.
  void _onCartChanged(
    BuildContext context,
    CartState state,
    AppLocalizations l10n,
  ) {
    if (state.itemCount > _lastCount) {
      final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(SnackBar(content: Text(l10n.itemAddedToCart)));
    }
    _lastCount = state.itemCount;
  }

  Widget _imageFallback(
    BuildContext context,
    Object error,
    StackTrace? stackTrace,
  ) {
    return Icon(
      Icons.image_not_supported_outlined,
      color: Theme.of(context).colorScheme.outline,
    );
  }
}
