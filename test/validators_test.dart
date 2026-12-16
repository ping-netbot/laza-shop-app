import 'package:flutter_test/flutter_test.dart';
import 'package:laza_shop_app/l10n/generated/app_localizations_en.dart';
import 'package:laza_shop_app/utils/validators.dart';

void main() {
  final AppLocalizationsEn l10n = AppLocalizationsEn();

  group('full name', () {
    test('rejects empty', () {
      expect(Validators.fullName('', l10n), l10n.validationNameRequired);
    });
    test('rejects a lower-case first letter', () {
      expect(Validators.fullName('amr', l10n), l10n.validationNameCapital);
    });
    test('accepts a capitalised name', () {
      expect(Validators.fullName('Amr Elsherif', l10n), isNull);
    });
  });

  group('email', () {
    test('rejects empty', () {
      expect(Validators.email('', l10n), l10n.validationEmailRequired);
    });
    test('rejects a value without @', () {
      expect(Validators.email('amr.example.com', l10n), l10n.validationEmailAt);
    });
    test('accepts a normal address', () {
      expect(Validators.email('amr@example.com', l10n), isNull);
    });
  });

  group('password', () {
    test('rejects a short password', () {
      expect(Validators.password('123', l10n), l10n.validationPasswordShort);
    });
    test('rejects a mismatched confirmation', () {
      expect(
        Validators.confirmPassword('abcdef', 'abcdeg', l10n),
        l10n.validationPasswordMismatch,
      );
    });
    test('accepts a matching confirmation', () {
      expect(Validators.confirmPassword('abcdef', 'abcdef', l10n), isNull);
    });
  });
}
