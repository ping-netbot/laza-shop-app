/// Events accepted by the ThemeBloc.
abstract class ThemeEvent {
  const ThemeEvent();
}

/// Flips between light and dark mode.
class ThemeToggled extends ThemeEvent {
  const ThemeToggled();
}
