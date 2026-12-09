import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../core/app_exception.dart';
import '../core/constants.dart';
import '../models/prayer_times.dart';

/// Example of integrating a third-party REST API (GET + JSON parsing).
///
/// The same pattern is used for any municipal system API: build the URL,
/// send the request with a timeout, check the status code, decode JSON,
/// convert it into a Dart model, and turn failures into friendly errors.
class PrayerApiService {
  final http.Client _client;
  PrayerApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<PrayerTimes> fetchSalalahTimes() async {
    try {
      final response = await _client
          .get(Uri.parse(AppConstants.prayerApiUrl)) // HTTPS only
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        throw const AppException('errServer');
      }

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return PrayerTimes.fromJson(json);
    } on SocketException {
      throw const AppException('errNetwork');
    } on TimeoutException {
      throw const AppException('errNetwork');
    } on FormatException {
      // Body was not valid JSON
      throw const AppException('errServer');
    }
  }
}
