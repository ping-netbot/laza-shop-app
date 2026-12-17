import 'package:flutter/widgets.dart';

/// The language the shop is rendered in.
class LocaleState {
  const LocaleState(this.locale);

  final Locale locale;

  bool get isArabic => locale.languageCode == 'ar';
}
