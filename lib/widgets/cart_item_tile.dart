import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/cart_item_model.dart';

/// One cart line: image, title, price and the remove action.
///
/// The tile is stateless: it shows what it is given and reports the remove tap
/// upwards, so the cart stays the only owner of cart data.
class CartItemTile extends StatelessWidget {
  const CartItemTile({
    required this.item,
    required this.onRemove,
    required this.removeLabel,
    super.key,
  });

  final CartItemModel item;
  final VoidCallback onRemove;
  final String removeLabel;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final NumberFormat currency = NumberFormat.currency(symbol: r'$');
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: <Widget>[
            Container(
              height: 62,
              width: 62,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Image.network(
                item.product.imageUrl,
                fit: BoxFit.contain,
                errorBuilder: _imageFallback,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    item.product.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${currency.format(item.product.price)} x ${item.quantity}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onRemove,
              tooltip: removeLabel,
              icon: Icon(
                Icons.delete_outline_rounded,
                color: theme.colorScheme.error,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imageFallback(
    BuildContext context,
    Object error,
    StackTrace? stackTrace,
  ) {
    return const Icon(Icons.image_not_supported_outlined);
  }
}
