import 'package:flutter/material.dart';

/// Holds the current language. Calling toggle() notifies listeners, so every
/// widget that uses context.tr(...) rebuilds in the new language, and
/// MaterialApp switches the layout direction (RTL for Arabic) automatically.
class LocaleProvider extends ChangeNotifier {
  Locale _locale = const Locale('ar');

  Locale get locale => _locale;
  bool get isArabic => _locale.languageCode == 'ar';

  void toggle() {
    _locale = isArabic ? const Locale('en') : const Locale('ar');
    notifyListeners();
  }
}
