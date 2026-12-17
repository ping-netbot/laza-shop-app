import '../l10n/generated/app_localizations.dart';

/// Form validation for the sign-up screen.
///
/// Messages come from the ARB files so a failing field explains itself in the
/// language the user is reading.
class Validators {
  const Validators._();

  static String? fullName(String? value, AppLocalizations l10n) {
    final String name = (value ?? '').trim();
    if (name.isEmpty) {
      return l10n.validationNameRequired;
    }
    if (name.substring(0, 1) != name.substring(0, 1).toUpperCase()) {
      return l10n.validationNameCapital;
    }
    return null;
  }

  static String? email(String? value, AppLocalizations l10n) {
    final String email = (value ?? '').trim();
    if (email.isEmpty) {
      return l10n.validationEmailRequired;
    }
    if (!email.contains('@') || email.startsWith('@') || email.endsWith('@')) {
      return l10n.validationEmailAt;
    }
    return null;
  }

  static String? password(String? value, AppLocalizations l10n) {
    final String password = value ?? '';
    if (password.isEmpty) {
      return l10n.validationPasswordRequired;
    }
    if (password.length < 6) {
      return l10n.validationPasswordShort;
    }
    return null;
  }

  static String? confirmPassword(
    String? value,
    String? password,
    AppLocalizations l10n,
  ) {
    final String confirmation = value ?? '';
    if (confirmation.isEmpty) {
      return l10n.validationConfirmRequired;
    }
    if (confirmation != password) {
      return l10n.validationPasswordMismatch;
    }
    return null;
  }
}
