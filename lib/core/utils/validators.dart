import '../constants/app_strings.dart';

class StoreValidators {
  StoreValidators._();

  static final RegExp _gstinPattern = RegExp(r'^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z][1-9A-Z]Z[0-9A-Z]$');
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? validateGstin(String value) {
    final trimmed = value.trim().toUpperCase();
    if (trimmed.isEmpty) return AppStrings.errGstinRequired;
    if (!_gstinPattern.hasMatch(trimmed)) return AppStrings.errGstinInvalid;
    return null;
  }

  static String? validateEmail(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return AppStrings.errEmailRequired;
    if (!_emailPattern.hasMatch(trimmed)) return AppStrings.errEmailInvalid;
    return null;
  }

  static String? validatePositiveAmount(String raw) {
    final parsed = double.tryParse(raw.trim());
    if (parsed == null || parsed <= 0) return AppStrings.errPositiveRate;
    return null;
  }
}
