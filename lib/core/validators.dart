import 'constants.dart';

/// Client-side input validation.
///
/// Each validator returns a translation KEY (or null when valid). The UI turns
/// the key into Arabic/English text. Remember: client validation is for UX
/// only. The real protection is the server-side check in firestore.rules,
/// because an attacker can skip the app and call Firebase directly.
class Validators {
  static final RegExp _emailRegex = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'errRequired';
    if (!_emailRegex.hasMatch(v)) return 'errEmail';
    return null;
  }

  static String? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'errRequired';
    if (v.length < 8) return 'errPasswordShort';
    // At least one letter and one number.
    if (!RegExp(r'[A-Za-z]').hasMatch(v) || !RegExp(r'\d').hasMatch(v)) {
      return 'errPasswordWeak';
    }
    return null;
  }

  static String? description(String? value) {
    final v = value?.trim() ?? '';
    if (v.length < AppConstants.descriptionMin) return 'errDescriptionShort';
    if (v.length > AppConstants.descriptionMax) return 'errDescriptionLong';
    return null;
  }
}
