import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../providers/locale_provider.dart';

/// Very small translation system: a map of keys to Arabic and English text.
///
/// Flutter also has a code-generation approach (gen-l10n with .arb files)
/// which is the "official" way for big apps. For a small app a map is easier
/// to read and to explain. Usage in a widget:  Text(context.tr('login'))
class AppStrings {
  static const Map<String, Map<String, String>> _values = {
    'appTitle': {'en': 'Dhofar Services', 'ar': 'خدمات ظفار'},
    'login': {'en': 'Log in', 'ar': 'تسجيل الدخول'},
    'register': {'en': 'Create account', 'ar': 'إنشاء حساب'},
    'logout': {'en': 'Log out', 'ar': 'تسجيل الخروج'},
    'email': {'en': 'Email', 'ar': 'البريد الإلكتروني'},
    'password': {'en': 'Password', 'ar': 'كلمة المرور'},
    'confirmPassword': {'en': 'Confirm password', 'ar': 'تأكيد كلمة المرور'},
    'noAccount': {'en': "Don't have an account? Create one", 'ar': 'ليس لديك حساب؟ أنشئ حساباً'},
    'haveAccount': {'en': 'Already have an account? Log in', 'ar': 'لديك حساب؟ سجّل الدخول'},
    'forgotPassword': {'en': 'Forgot password?', 'ar': 'نسيت كلمة المرور؟'},
    'resetSent': {'en': 'Password reset email sent', 'ar': 'تم إرسال رابط إعادة التعيين'},
    'myReports': {'en': 'My reports', 'ar': 'بلاغاتي'},
    'newReport': {'en': 'New report', 'ar': 'بلاغ جديد'},
    'prayerTimes': {'en': 'Prayer times', 'ar': 'أوقات الصلاة'},
    'admin': {'en': 'Admin', 'ar': 'الإدارة'},
    'allReports': {'en': 'All reports', 'ar': 'كل البلاغات'},
    'category': {'en': 'Category', 'ar': 'التصنيف'},
    'description': {'en': 'Description', 'ar': 'الوصف'},
    'addPhoto': {'en': 'Add photo', 'ar': 'إضافة صورة'},
    'camera': {'en': 'Camera', 'ar': 'الكاميرا'},
    'gallery': {'en': 'Gallery', 'ar': 'المعرض'},
    'getLocation': {'en': 'Use my location', 'ar': 'استخدم موقعي'},
    'locationSaved': {'en': 'Location added', 'ar': 'تمت إضافة الموقع'},
    'submit': {'en': 'Submit report', 'ar': 'إرسال البلاغ'},
    'reportSent': {'en': 'Report submitted. Thank you!', 'ar': 'تم إرسال البلاغ. شكراً لك!'},
    'noReports': {'en': 'No reports yet. Tap + to add one.', 'ar': 'لا توجد بلاغات بعد. اضغط + لإضافة بلاغ.'},
    'retry': {'en': 'Retry', 'ar': 'إعادة المحاولة'},
    'salalah': {'en': 'Salalah', 'ar': 'صلالة'},
    'changeStatus': {'en': 'Change status', 'ar': 'تغيير الحالة'},
    'language': {'en': 'العربية', 'ar': 'English'},
    // Statuses
    'status_new': {'en': 'New', 'ar': 'جديد'},
    'status_in_progress': {'en': 'In progress', 'ar': 'قيد المعالجة'},
    'status_done': {'en': 'Done', 'ar': 'تم الحل'},
    // Categories
    'cat_roads': {'en': 'Roads', 'ar': 'الطرق'},
    'cat_lighting': {'en': 'Street lighting', 'ar': 'إنارة الشوارع'},
    'cat_waste': {'en': 'Waste', 'ar': 'النفايات'},
    'cat_water': {'en': 'Water leak', 'ar': 'تسرب مياه'},
    'cat_other': {'en': 'Other', 'ar': 'أخرى'},
    // Prayer names (keys match the JSON field names returned by the API)
    'Fajr': {'en': 'Fajr', 'ar': 'الفجر'},
    'Sunrise': {'en': 'Sunrise', 'ar': 'الشروق'},
    'Dhuhr': {'en': 'Dhuhr', 'ar': 'الظهر'},
    'Asr': {'en': 'Asr', 'ar': 'العصر'},
    'Maghrib': {'en': 'Maghrib', 'ar': 'المغرب'},
    'Isha': {'en': 'Isha', 'ar': 'العشاء'},
    // Errors
    'errRequired': {'en': 'This field is required', 'ar': 'هذا الحقل مطلوب'},
    'errEmail': {'en': 'Enter a valid email', 'ar': 'أدخل بريداً إلكترونياً صحيحاً'},
    'errPasswordShort': {'en': 'At least 8 characters', 'ar': '8 أحرف على الأقل'},
    'errPasswordWeak': {'en': 'Use letters and numbers', 'ar': 'استخدم حروفاً وأرقاماً'},
    'errPasswordMatch': {'en': 'Passwords do not match', 'ar': 'كلمتا المرور غير متطابقتين'},
    'errDescriptionShort': {'en': 'At least 10 characters', 'ar': '10 أحرف على الأقل'},
    'errDescriptionLong': {'en': 'At most 500 characters', 'ar': '500 حرف كحد أقصى'},
    'errInvalidCredentials': {'en': 'Wrong email or password', 'ar': 'البريد أو كلمة المرور غير صحيحة'},
    'errEmailInUse': {'en': 'This email is already registered', 'ar': 'هذا البريد مسجل مسبقاً'},
    'errTooManyRequests': {'en': 'Too many attempts. Try again later', 'ar': 'محاولات كثيرة. حاول لاحقاً'},
    'errNetwork': {'en': 'No internet connection', 'ar': 'لا يوجد اتصال بالإنترنت'},
    'errPermission': {'en': 'You are not allowed to do this', 'ar': 'ليست لديك صلاحية لهذا الإجراء'},
    'errLocationOff': {'en': 'Turn on location services', 'ar': 'فعّل خدمة الموقع'},
    'errLocationDenied': {'en': 'Location permission denied', 'ar': 'تم رفض إذن الموقع'},
    'errPhotoTooBig': {'en': 'Photo is larger than 5 MB', 'ar': 'حجم الصورة أكبر من 5 ميجابايت'},
    'errServer': {'en': 'Server error. Try again', 'ar': 'خطأ في الخادم. حاول مرة أخرى'},
    'errUnknown': {'en': 'Something went wrong', 'ar': 'حدث خطأ ما'},
  };

  static String get(String key, String languageCode) {
    return _values[key]?[languageCode] ?? _values[key]?['en'] ?? key;
  }
}

extension TranslateX on BuildContext {
  /// Translate a key using the current language from LocaleProvider.
  String tr(String key) =>
      AppStrings.get(key, watch<LocaleProvider>().locale.languageCode);
}
