import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/cart/cart_bloc.dart';
import '../blocs/cart/cart_event.dart';
import '../blocs/cart/cart_state.dart';
import '../blocs/locale/locale_cubit.dart';
import '../blocs/locale/locale_state.dart';
import '../blocs/product/product_cubit.dart';
import '../blocs/product/product_state.dart';
import '../blocs/theme/theme_bloc.dart';
import '../blocs/theme/theme_event.dart';
import '../blocs/theme/theme_state.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/product_model.dart';
import '../services/product_exception.dart';
import '../utils/app_routes.dart';
import '../utils/responsive.dart';
import '../widgets/banner_page_view.dart';
import '../widgets/error_view.dart';
import '../widgets/product_card.dart';

/// Product listing with the featured banner, the grid and the cart entry point.
///
/// The screen owns no product data of its own: it asks ProductCubit for the list
/// once, then draws whatever the current ProductState says. That keeps the three
/// states the brief asks for (loading spinner, grid, friendly error) in one
/// place instead of scattered across widgets.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Asking the cubit for products here, rather than in build, means the fetch
    // runs once when the screen appears and not again on every rebuild.
    context.read<ProductCubit>().loadProducts();
  }

  /// Sends one add event to the CartBloc and confirms it to the shopper.
  ///
  /// The SnackBar is shown here rather than inside the bloc because it is a
  /// one-off piece of feedback, not part of the cart state.
  void _addToCart(ProductModel product) {
    context.read<CartBloc>().add(AddToCart(product));
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).itemAddedToCart),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _openDetails(ProductModel product) {
    Navigator.of(context)
        .pushNamed(AppRoutes.productDetails, arguments: product);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    // BlocBuilder rebuilds only this body when the product state changes, so the
    // AppBar and its buttons keep their own state.
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: <Widget>[
          _buildLanguageButton(l10n),
          _buildThemeButton(l10n),
          _buildCartButton(l10n),
        ],
      ),
      body: BlocBuilder<ProductCubit, ProductState>(
        builder: (BuildContext context, ProductState state) {
          if (state.status == ProductStatus.loading && state.products.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == ProductStatus.error && state.products.isEmpty) {
            return ErrorView(
              message: _errorMessage(l10n, state.error),
              retryLabel: l10n.retry,
              onRetry: () => context.read<ProductCubit>().loadProducts(),
            );
          }
          return _buildCatalog(context, state, l10n);
        },
      ),
    );
  }

  Widget _buildCatalog(
    BuildContext context,
    ProductState state,
    AppLocalizations l10n,
  ) {
    // MediaQuery drives the responsive part: the width decides the column count.
    final double width = MediaQuery.sizeOf(context).width;
    final int columns = gridColumnsForWidth(width);
    return RefreshIndicator(
      onRefresh: () => context.read<ProductCubit>().refresh(),
      child: CustomScrollView(
        slivers: <Widget>[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: BannerPageView(
                products: state.featured,
                onTap: _openDetails,
              ),
            ),
          ),
          if (state.isFromCache) _buildCacheNotice(context, l10n),
          _buildSectionTitle(context, l10n),
          _buildGrid(state, columns, l10n),
          const SliverToBoxAdapter(child: SizedBox(height: 20)),
        ],
      ),
    );
  }

  /// Shown when the list on screen came from shared_preferences, either because
  /// the app just started or because the API call failed. Saying so is friendlier
  /// than letting the shopper believe they are looking at live prices.
  Widget _buildCacheNotice(BuildContext context, AppLocalizations l10n) {
    final ThemeData theme = Theme.of(context);
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: theme.colorScheme.secondaryContainer,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: <Widget>[
              Icon(
                Icons.cloud_off_rounded,
                size: 16,
                color: theme.colorScheme.onSecondaryContainer,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.cachedNotice,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, AppLocalizations l10n) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
        child: Text(
          l10n.products,
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  /// The grid itself. SliverGrid builds cards lazily as they scroll into view,
  /// which keeps memory flat no matter how long the product list gets.
  Widget _buildGrid(ProductState state, int columns, AppLocalizations l10n) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.66,
        ),
        delegate: SliverChildBuilderDelegate(
          _buildCard,
          childCount: state.products.length,
        ),
      ),
    );
  }

  Widget _buildCard(BuildContext context, int index) {
    final ProductState state = context.read<ProductCubit>().state;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ProductModel product = state.products[index];
    return ProductCard(
      product: product,
      addToCartTooltip: l10n.addToCart,
      onTap: () => _openDetails(product),
      onAddToCart: () => _addToCart(product),
    );
  }

  Widget _buildLanguageButton(AppLocalizations l10n) {
    return BlocBuilder<LocaleCubit, LocaleState>(
      builder: (BuildContext context, LocaleState state) {
        return TextButton(
          onPressed: () => context.read<LocaleCubit>().toggle(),
          child: Text(state.isArabic ? l10n.english : l10n.arabic),
        );
      },
    );
  }

  Widget _buildThemeButton(AppLocalizations l10n) {
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (BuildContext context, ThemeState state) {
        return IconButton(
          tooltip: l10n.toggleTheme,
          onPressed: () => context.read<ThemeBloc>().add(const ThemeToggled()),
          icon: Icon(
            state.isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          ),
        );
      },
    );
  }

  Widget _buildCartButton(AppLocalizations l10n) {
    return BlocBuilder<CartBloc, CartState>(
      builder: (BuildContext context, CartState state) {
        return Stack(
          alignment: Alignment.center,
          children: <Widget>[
            IconButton(
              tooltip: l10n.cart,
              onPressed: () => Navigator.of(context).pushNamed(AppRoutes.cart),
              icon: const Icon(Icons.shopping_cart_outlined),
            ),
            if (state.itemCount > 0)
              Positioned(
                right: 6,
                top: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    state.itemCount.toString(),
                    style: const TextStyle(color: Colors.white, fontSize: 11),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  String _errorMessage(AppLocalizations l10n, ProductError? error) {
    if (error == ProductError.network) {
      return l10n.errorNetwork;
    }
    if (error == ProductError.timeout) {
      return l10n.errorTimeout;
    }
    if (error == ProductError.empty) {
      return l10n.errorEmpty;
    }
    return l10n.errorServer;
  }
}
