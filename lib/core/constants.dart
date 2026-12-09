/// App-wide constants. Keeping them in one place avoids "magic strings"
/// spread across the code (easy to explain in an interview: single source of truth).
class AppConstants {
  // Firestore collection names
  static const String reportsCollection = 'reports';
  static const String usersCollection = 'users';
  static const String adminsCollection = 'admins';

  // Report categories (the same list is checked again in firestore.rules)
  static const List<String> categories = [
    'roads',
    'lighting',
    'waste',
    'water',
    'other',
  ];

  // Validation limits (also enforced server-side in firestore.rules)
  static const int descriptionMin = 10;
  static const int descriptionMax = 500;
  static const int maxPhotoBytes = 5 * 1024 * 1024; // 5 MB

  // REST API: Aladhan prayer times. method=8 is the "Gulf Region" calculation.
  static const String prayerApiUrl =
      'https://api.aladhan.com/v1/timingsByCity?city=Salalah&country=Oman&method=8';
}
