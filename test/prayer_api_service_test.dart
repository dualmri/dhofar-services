import 'dart:convert';

import 'package:dhofar_services/core/app_exception.dart';
import 'package:dhofar_services/services/prayer_api_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Tests the REST API code WITHOUT internet, using a fake (mock) HTTP client.
/// This is why the service accepts an http.Client in its constructor
/// (dependency injection).
void main() {
  test('parses prayer times JSON', () async {
    final mock = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'code': 200,
          'data': {
            'timings': {
              'Fajr': '05:12',
              'Sunrise': '06:30',
              'Dhuhr': '12:01',
              'Asr': '15:15',
              'Maghrib': '17:35',
              'Isha': '18:50 (+04)',
            },
            'date': {
              'readable': '08 Dec 2026',
              'hijri': {'date': '17-06-1448'},
            },
          },
        }),
        200,
      );
    });

    final times = await PrayerApiService(client: mock).fetchSalalahTimes();

    expect(times.timings['Fajr'], '05:12');
    expect(times.timings['Isha'], '18:50'); // timezone suffix removed
    expect(times.readableDate, '08 Dec 2026');
  });

  test('throws a friendly error on server failure', () async {
    final mock = MockClient((_) async => http.Response('oops', 500));
    expect(
      PrayerApiService(client: mock).fetchSalalahTimes(),
      throwsA(isA<AppException>()),
    );
  });
}
