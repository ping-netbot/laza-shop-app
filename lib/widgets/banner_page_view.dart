import 'package:flutter/material.dart';

import '../models/product_model.dart';

/// Paged banner of featured products at the top of the home screen.
///
/// A PageView with a 0.9 viewport fraction shows the next card peeking in, which
/// is what tells the shopper the banner can be swiped. The dots below track the
/// PageController so the position is readable at a glance.
class BannerPageView extends StatefulWidget {
  const BannerPageView({
    required this.products,
    required this.onTap,
    super.key,
  });

  final List<ProductModel> products;
  final void Function(ProductModel product) onTap;

  @override
  State<BannerPageView> createState() => _BannerPageViewState();
}

class _BannerPageViewState extends State<BannerPageView> {
  final PageController _controller = PageController(viewportFraction: 0.9);
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    if (widget.products.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      children: <Widget>[
        SizedBox(
          height: 160,
          child: PageView.builder(
            controller: _controller,
            itemCount: widget.products.length,
            onPageChanged: (int index) => setState(() => _page = index),
            itemBuilder: (BuildContext context, int index) =>
                _buildPage(context, theme, widget.products[index]),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List<Widget>.generate(widget.products.length, (int index) {
            final bool active = index == _page;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              height: 6,
              width: active ? 18 : 6,
              decoration: BoxDecoration(
                color: active
                    ? theme.colorScheme.primary
                    : theme.colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(6),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildPage(
    BuildContext context,
    ThemeData theme,
    ProductModel product,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: GestureDetector(
        onTap: () => widget.onTap(product),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
              colors: <Color>[
                theme.colorScheme.primary.withValues(alpha: 0.14),
                theme.colorScheme.secondary.withValues(alpha: 0.10),
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    product.title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Image.network(
                  product.imageUrl,
                  width: 96,
                  fit: BoxFit.contain,
                  errorBuilder: _imageFallback,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _imageFallback(
    BuildContext context,
    Object error,
    StackTrace? stackTrace,
  ) {
    return const SizedBox(height: 96, width: 96);
  }
}
