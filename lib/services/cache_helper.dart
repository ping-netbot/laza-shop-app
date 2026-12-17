import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/product_model.dart';

/// Everything the app keeps on the device.
///
/// The product list is cached here so a restart shows the shop immediately and
/// keeps working offline; the theme and language choices are stored next to it.
///
/// The product list is stored as JSON produced by ProductModel.toJson, so the
/// cached copy is read back through the same fromJson factory the API uses and
/// there is only one parsing path to keep correct.
class CacheHelper {
  CacheHelper._(this._preferences);

  final SharedPreferences _preferences;

  static const String _productsKey = 'cached_products';
  static const String _themeKey = 'is_dark_mode';
  static const String _languageKey = 'language_code';

  static Future<CacheHelper> create() async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    return CacheHelper._(preferences);
  }

  Future<void> saveProducts(List<ProductModel> products) async {
    final String payload = jsonEncode(
      products.map((ProductModel product) => product.toJson()).toList(),
    );
    await _preferences.setString(_productsKey, payload);
  }

  List<ProductModel> readProducts() {
    final String? raw = _preferences.getString(_productsKey);
    if (raw == null || raw.isEmpty) {
      return const <ProductModel>[];
    }
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List<Object?>) {
        return const <ProductModel>[];
      }
      return decoded
          .whereType<Map<Object?, Object?>>()
          .map(
            (Map<Object?, Object?> item) =>
                ProductModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList(growable: false);
    } on FormatException {
      return const <ProductModel>[];
    }
  }

  bool get isDarkMode => _preferences.getBool(_themeKey) ?? false;

  Future<void> saveDarkMode(bool value) =>
      _preferences.setBool(_themeKey, value);

  String? get languageCode => _preferences.getString(_languageKey);

  Future<void> saveLanguageCode(String value) =>
      _preferences.setString(_languageKey, value);
}
