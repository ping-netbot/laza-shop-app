import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laza_shop_app/blocs/cart/cart_bloc.dart';
import 'package:laza_shop_app/blocs/locale/locale_cubit.dart';
import 'package:laza_shop_app/blocs/product/product_cubit.dart';
import 'package:laza_shop_app/blocs/theme/theme_bloc.dart';
import 'package:laza_shop_app/l10n/generated/app_localizations.dart';
import 'package:laza_shop_app/models/product_model.dart';
import 'package:laza_shop_app/screens/home_screen.dart';
import 'package:laza_shop_app/services/cache_helper.dart';
import 'package:laza_shop_app/services/product_service.dart';
import 'package:laza_shop_app/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A ProductService that answers from memory, so the responsive test never
/// touches the network.
class _FakeProductService extends ProductService {
  _FakeProductService(this.products) : super(dio: Dio());

  final List<ProductModel> products;

  @override
  Future<List<ProductModel>> fetchProducts() async => products;
}

ProductModel _product(int id) => ProductModel(
  id: id,
  title: 'Product $id',
  price: 10 * id.toDouble(),
  description: 'Description $id',
  category: "men's clothing",
  imageUrl: '',
  rating: 4,
);

Future<void> _pumpHome(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues(<String, Object>{});
  final CacheHelper cacheHelper = await CacheHelper.create();

  await tester.pumpWidget(
    MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<ThemeBloc>(create: (_) => ThemeBloc(cacheHelper)),
        BlocProvider<LocaleCubit>(create: (_) => LocaleCubit(cacheHelper)),
        BlocProvider<CartBloc>(create: (_) => CartBloc()),
        BlocProvider<ProductCubit>(
          create: (_) => ProductCubit(
            productService: _FakeProductService(<ProductModel>[
              _product(1),
              _product(2),
              _product(3),
              _product(4),
              _product(5),
              _product(6),
            ]),
            cacheHelper: cacheHelper,
          ),
        ),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: AppTheme.light(isArabic: false),
        home: const HomeScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

int _columns(WidgetTester tester) {
  final SliverGrid grid = tester.widget<SliverGrid>(find.byType(SliverGrid));
  final SliverGridDelegateWithFixedCrossAxisCount delegate =
      grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
  return delegate.crossAxisCount;
}

void main() {
  testWidgets('the home grid is two columns on a phone', (
    WidgetTester tester,
  ) async {
    await _pumpHome(tester, const Size(360, 800));
    expect(_columns(tester), 2);
    expect(find.byType(Card), findsWidgets);
  });

  testWidgets('the home grid widens on a tablet width', (
    WidgetTester tester,
  ) async {
    await _pumpHome(tester, const Size(1000, 800));
    expect(_columns(tester), 4);
  });
}
