import 'package:flutter_test/flutter_test.dart';
import 'package:laza_shop_app/utils/responsive.dart';

void main() {
  group('gridColumnsForWidth', () {
    test('keeps the two column grid the brief asks for on a phone', () {
      expect(gridColumnsForWidth(320), 2);
      expect(gridColumnsForWidth(360), 2);
      expect(gridColumnsForWidth(414), 2);
    });

    test('widens the grid on a tablet so cards stay readable', () {
      expect(gridColumnsForWidth(600), 3);
      expect(gridColumnsForWidth(834), 3);
    });

    test('uses four columns on a desktop width', () {
      expect(gridColumnsForWidth(900), 4);
      expect(gridColumnsForWidth(1440), 4);
    });
  });
}
