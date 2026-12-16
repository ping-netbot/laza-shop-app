import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../services/cache_helper.dart';
import 'locale_state.dart';

/// Switches the app between English and Arabic at runtime and remembers the
/// choice, so the next launch opens in the same language.
class LocaleCubit extends Cubit<LocaleState> {
  LocaleCubit(this._cacheHelper)
    : super(
        LocaleState(Locale(_cacheHelper.languageCode == 'ar' ? 'ar' : 'en')),
      );

  final CacheHelper _cacheHelper;

  Future<void> toggle() async {
    final String next = state.isArabic ? 'en' : 'ar';
    emit(LocaleState(Locale(next)));
    await _cacheHelper.saveLanguageCode(next);
  }
}
