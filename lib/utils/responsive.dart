/// How many product cards fit across the screen.
///
/// The brief asks for a two column grid, which is what a phone gets. Tablets and
/// desktop windows get more columns so the same build stays usable instead of
/// stretching two huge cards across the screen.
///
/// The rule lives here, outside the widget, so it can be unit tested at the exact
/// widths the app is expected to run at.
int gridColumnsForWidth(double width) {
  if (width >= 900) {
    return 4;
  }
  if (width >= 600) {
    return 3;
  }
  return 2;
}
