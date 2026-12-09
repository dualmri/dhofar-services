/// Result of the Aladhan REST API, parsed from JSON.
///
/// Example of the JSON we receive:
/// {
///   "code": 200,
///   "data": {
///     "timings": { "Fajr": "05:12", "Sunrise": "06:30", "Dhuhr": "12:01", ... },
///     "date": { "readable": "08 Dec 2026", "hijri": { "date": "17-06-1448" } }
///   }
/// }
class PrayerTimes {
  /// Only the prayers we show, in display order.
  static const List<String> names = [
    'Fajr',
    'Sunrise',
    'Dhuhr',
    'Asr',
    'Maghrib',
    'Isha',
  ];

  final Map<String, String> timings;
  final String readableDate;
  final String hijriDate;

  const PrayerTimes({
    required this.timings,
    required this.readableDate,
    required this.hijriDate,
  });

  factory PrayerTimes.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>;
    final rawTimings = data['timings'] as Map<String, dynamic>;
    final date = data['date'] as Map<String, dynamic>;

    return PrayerTimes(
      timings: {
        for (final name in names)
          // Some APIs return "05:12 (+04)"; keep only the HH:mm part.
          name: (rawTimings[name] as String? ?? '--:--').split(' ').first,
      },
      readableDate: date['readable'] as String? ?? '',
      hijriDate: (date['hijri'] as Map<String, dynamic>?)?['date'] as String? ?? '',
    );
  }
}
