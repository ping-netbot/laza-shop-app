import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'blocs/cart/cart_bloc.dart';
import 'blocs/locale/locale_cubit.dart';
import 'blocs/locale/locale_state.dart';
import 'blocs/product/product_cubit.dart';
import 'blocs/theme/theme_bloc.dart';
import 'blocs/theme/theme_state.dart';
import 'l10n/generated/app_localizations.dart';
import 'services/cache_helper.dart';
import 'services/product_service.dart';
import 'theme/app_theme.dart';
import 'utils/app_routes.dart';

/// Entry point.
///
/// The cache is created before the first frame so the theme, the language and
/// the saved products are already available when the app starts.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final CacheHelper cacheHelper = await CacheHelper.create();
  runApp(
    MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<ThemeBloc>(create: (_) => ThemeBloc(cacheHelper)),
        BlocProvider<LocaleCubit>(create: (_) => LocaleCubit(cacheHelper)),
        BlocProvider<CartBloc>(create: (_) => CartBloc()),
        BlocProvider<ProductCubit>(
          create: (_) => ProductCubit(
            productService: ProductService(),
            cacheHelper: cacheHelper,
          ),
        ),
      ],
      child: const LazaShopApp(),
    ),
  );
}

/// Root widget: applies the theme and the language chosen in the blocs.
class LazaShopApp extends StatelessWidget {
  const LazaShopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (BuildContext context, ThemeState themeState) {
        return BlocBuilder<LocaleCubit, LocaleState>(
          builder: (BuildContext context, LocaleState localeState) {
            final bool isArabic = localeState.isArabic;
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              onGenerateRoute: AppRoutes.onGenerateRoute,
              initialRoute: AppRoutes.signUp,
              locale: localeState.locale,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              theme: AppTheme.light(isArabic: isArabic),
              darkTheme: AppTheme.dark(isArabic: isArabic),
              themeMode: themeState.isDark ? ThemeMode.dark : ThemeMode.light,
            );
          },
        );
      },
    );
  }
}
