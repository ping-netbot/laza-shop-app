# Laza Shop

Laza Shop is a Flutter e-commerce app built for the Sprint 2 capstone "Capstone: End-to-End Flutter
E-Commerce App". It has a validated sign-up flow, live products from `https://fakestoreapi.com/products`
through Dio, a cart driven by BLoC, English and Arabic with a runtime language switch, light and dark themes,
and animated transitions between screens.

If you are reviewing it, three commands show you everything:

```bash
flutter pub get     # resolves packages and generates the localisation code
flutter analyze     # 0 errors, 0 warnings
flutter test        # 18 tests, all passing
flutter run         # the app itself
```

The app opens on Sign Up. Fill the four fields, tap Create account, close the "Account created successfully"
dialog and the Home screen fades in with the product grid.

## Where each requirement lives

Every functional requirement in the brief, and the file that satisfies it:

| Brief requirement | Where it is |
| --- | --- |
| 1 - Sign up with four validated fields (capital first letter, `@` in the email, 6+ character password, matching confirmation) | `lib/screens/sign_up_screen.dart`, rules in `lib/utils/validators.dart` |
| 1 - "Account created successfully" dialog | `lib/screens/sign_up_screen.dart` (`_submit`) |
| 1 - Fade transition to Home after the dialog closes | `lib/utils/app_routes.dart` (`_fade`) |
| 1 - Inline error message per field | `lib/widgets/app_text_field.dart` (validators render under each field) |
| 1 - ThemeBloc applied on this screen | `lib/screens/sign_up_screen.dart` (`_buildAppBarActions`) |
| 2 - Responsive layout with MediaQuery | `lib/screens/home_screen.dart` (`_buildCatalog`), rule in `lib/utils/responsive.dart` |
| 2 - PageView banner of featured products | `lib/widgets/banner_page_view.dart` |
| 2 - Products fetched from fakestoreapi.com with Dio | `lib/services/product_service.dart` |
| 2 - CircularProgressIndicator while loading | `lib/screens/home_screen.dart` (`build`) |
| 2 - GridView, two columns, image / title / price / add-to-cart icon | `lib/screens/home_screen.dart` (`_buildGrid`), `lib/widgets/product_card.dart` |
| 2 - Add-to-cart dispatches to CartBloc and shows "Item added to cart" | `lib/screens/home_screen.dart` (`_addToCart`) |
| 2 - Product list cached with shared_preferences and loaded on restart | `lib/services/cache_helper.dart`, `lib/blocs/product/product_cubit.dart` |
| 2 - API errors handled with a friendly message | `lib/services/product_exception.dart`, `lib/widgets/error_view.dart` |
| 2 - Theme toggle in the AppBar | `lib/screens/home_screen.dart` (`_buildThemeButton`) |
| 3 - Product data passed as navigation arguments | `lib/utils/app_routes.dart` (`productDetails` route) |
| 3 - Image, title, description, price, category | `lib/screens/product_details_screen.dart` |
| 3 - BlocConsumer for the cart count and the confirmation SnackBar | `lib/screens/product_details_screen.dart` |
| 4 - BlocBuilder for the cart list | `lib/screens/cart_screen.dart` |
| 4 - Image, title, price and remove per line | `lib/widgets/cart_item_tile.dart` |
| 4 - Remove event updates the UI reactively | `lib/blocs/cart/cart_bloc.dart` (`_onRemove`) |
| 4 - Total that updates with the state | `lib/blocs/cart/cart_state.dart` (`total`) |
| 4 - BlocListener SnackBar when the cart becomes empty | `lib/screens/cart_screen.dart` (`_onCartChanged`) |
| 5 - CartBloc with add, remove and clear | `lib/blocs/cart/cart_bloc.dart`, `lib/blocs/cart/cart_event.dart` |
| 5 - ThemeBloc wrapping MaterialApp | `lib/main.dart` (`LazaShopApp`) |
| 5 - ProductCubit with loading, loaded and error states | `lib/blocs/product/product_cubit.dart`, `lib/blocs/product/product_state.dart` |
| 6 - All strings localised, no hard-coded text | `lib/l10n/app_en.arb`, `lib/l10n/app_ar.arb` (39 keys each, all used) |
| 6 - Runtime EN/AR toggle | `lib/blocs/locale/locale_cubit.dart`, language button in both AppBars |
| Non-functional - one file per screen, bloc, model, service and widget | the tree below |
| Non-functional - `fromJson` on every API model | `lib/models/product_model.dart` |
| Non-functional - short comments on BLoC logic, API calls and caching | every bloc, `product_service.dart` and `cache_helper.dart` |
| Non-functional - responsive, tested at two screen sizes | `test/home_screen_responsive_test.dart` (360x800 and 1000x800) |
| Non-functional - no unhandled network errors | `product_service.dart` maps every `DioException` to a `ProductException` |
| Non-functional - no unused code or ARB entries | `flutter analyze` is clean; every ARB key is referenced |
| Non-functional - `dart format .` | run before publishing |

## How the code is organised

```
laza_shop_app/
├── lib/
│   ├── main.dart                 # creates the cache, provides the four blocs, builds MaterialApp
│   ├── blocs/
│   │   ├── cart/                 # cart_bloc + cart_event + cart_state: the cart and its total
│   │   ├── theme/                # theme_bloc + theme_event + theme_state: light/dark, persisted
│   │   ├── product/              # product_cubit + product_state: fetch, cache, loading/loaded/error
│   │   └── locale/               # locale_cubit + locale_state: the EN/AR switch, persisted
│   ├── models/                   # product_model (fromJson/toJson), cart_item_model
│   ├── services/                 # product_service (Dio), cache_helper (shared_preferences),
│   │                             # product_exception (the error types the UI can show)
│   ├── screens/                  # sign_up, home, product_details, cart
│   ├── widgets/                  # product_card, cart_item_tile, banner_page_view, app_text_field,
│   │                             # primary_button, error_view
│   ├── theme/                    # app_theme: light and dark, Poppins for English and Cairo for Arabic
│   ├── utils/                    # validators, app_routes (named routes and transitions), responsive
│   └── l10n/                     # app_en.arb, app_ar.arb
├── assets/images/                # logo
├── test/                         # validators, cart bloc, responsive rule, home grid at two widths
├── android/  ios/                # platform folders, unchanged apart from the app label
├── pubspec.yaml
└── README.md
```

The files the brief names are all present at the paths it lists. The extra files are the ones a clean
structure needs once the screens exist: `product_state.dart` next to the cubit, one file per error type, a
locale cubit so the language switch is state and not a local variable, `theme/` for the two themes, and
`utils/responsive.dart` so the column rule can be tested without a widget tree.

## The design decisions, in plain language

**Why BLoC for everything.** The brief asks for it, and it earns its place: the cart badge on Home, the cart
count on Product Details and the cart screen all read the same `CartState`, so adding a product in one place
updates the other two without any screen talking to another screen. States are immutable, and each event
handler builds a new list rather than mutating one, which is what makes `BlocBuilder` repaint reliably.

**Why the total is computed, not stored.** `CartState.total` adds up the line totals on every read. A stored
total can drift from the list after an edit; a computed one cannot.

**Why the cache is read first.** `ProductCubit.loadProducts` emits the cached list, then calls the API and
replaces it. A restart shows the shop immediately instead of an empty spinner, and if the API fails while a
cached list is on screen the list stays with a "showing saved products" notice. With nothing cached, the
state becomes an error and the screen shows a retry button.

**Why Dio failures stop at the service.** `ProductService` turns every `DioException` into a
`ProductException` carrying a `ProductError` (network, timeout, empty, server). Screens never see a Dio type,
and `home_screen` maps the error to a localised sentence. No exception escapes unhandled.

**Why named routes with explicit transitions.** `AppRoutes.onGenerateRoute` is one place to see the four
routes, the fade the brief asks for on the sign-up flow, and the slide used for the detail and cart screens.
The product travels as the route argument, so the details screen never re-fetches what the grid already has.

**Why a LocaleCubit as well as ThemeBloc.** The brief requires the language switch and requires ThemeBloc;
keeping the two separate means the language can change without rebuilding the theme tree and vice versa. Both
persist through the same `CacheHelper`, so the next launch opens in the language and theme last used.

**Why localisation is real.** Both ARB files hold the same 39 keys, the generated `AppLocalizations` is the
only source of UI text, and the app sets `locale` from the cubit with the Flutter localisation delegates
registered, so Arabic also flips the layout to right-to-left. Generated code is git-ignored because
`flutter pub get` produces it.

## Verification

* `flutter analyze` - 0 errors, 0 warnings. The remaining notices are this SDK's hint to move to
  `package:material_ui`; the app keeps the standard `package:flutter/material.dart` import that every
  Flutter project uses.
* `flutter test` - 18 tests:
  * 9 validator tests (name capitalisation, `@` in the email, password length, matching confirmation)
  * 4 cart bloc tests (empty start, add sets the total, adding twice bumps the quantity, removing the last
    line empties the cart)
  * 3 responsive rule tests (phone widths give 2 columns, tablet 3, desktop 4)
  * 2 widget tests that render the Home screen at 360x800 and at 1000x800 and read the grid's column count
* `dart format .` - run over `lib` and `test` before publishing.

## Setup

```bash
flutter --version    # built and checked with Flutter 3.50.3 / Dart 3.14.3
flutter pub get      # packages plus the generated localisations
flutter run          # pick a device or emulator
```

No API key, account or `.env` file is needed: fakestoreapi.com is public, and Android's `INTERNET`
permission is already declared in `android/app/src/main/AndroidManifest.xml`. The app runs on an Android
emulator, an iOS simulator or Chrome; the only thing that changes between them is the screen width, which is
what the responsive rule handles.

## Screenshots the submission needs

The brief asks for six screenshots. They have to be captured on a running device or emulator, because they
show the app as it renders there:

| Screenshot | How to reach it |
| --- | --- |
| Sign Up with validation errors visible | Open the app, tap Create account with the fields empty or invalid |
| Home with fetched products in the grid | Fill the form, close the dialog, land on Home |
| Product Details | Tap any product card |
| Cart with items and the total | Add two products, open the cart from the AppBar |
| Arabic locale | Tap the language button in the AppBar, then repeat the screens above |
| Dark mode | Tap the theme button in the AppBar |

Save them under `docs/screenshots/` and reference them from this section.

## What this sprint does not include

* Sign-up validates the form and confirms locally. There is no backend account service in this brief, and no
  credentials or keys are invented anywhere in the project.
* There is no checkout or payment step. `ClearCart` exists on `CartBloc` for the sprint that adds one.
* The cart lives for the session; only the product list, the theme and the language persist.
