import 'package:flutter_bloc/flutter_bloc.dart';

import '../../services/cache_helper.dart';
import 'theme_event.dart';
import 'theme_state.dart';

/// Owns the light/dark choice for the whole app.
///
/// The starting value comes from the cache, so the theme the shopper picked
/// last time is still applied on the next launch.
class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  ThemeBloc(this._cacheHelper)
    : super(ThemeState(isDark: _cacheHelper.isDarkMode)) {
    on<ThemeToggled>(_onToggled);
  }

  final CacheHelper _cacheHelper;

  Future<void> _onToggled(ThemeToggled event, Emitter<ThemeState> emit) async {
    final bool next = !state.isDark;
    emit(ThemeState(isDark: next));
    await _cacheHelper.saveDarkMode(next);
  }
}
