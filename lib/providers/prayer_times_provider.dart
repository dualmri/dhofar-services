import 'package:flutter/foundation.dart';

import '../core/app_exception.dart';
import '../models/prayer_times.dart';
import '../services/prayer_api_service.dart';

/// Classic "loading / error / data" state for a network call.
class PrayerTimesProvider extends ChangeNotifier {
  final PrayerApiService _api;
  PrayerTimesProvider(this._api);

  PrayerTimes? _times;
  bool _isLoading = false;
  String? _errorKey;

  PrayerTimes? get times => _times;
  bool get isLoading => _isLoading;
  String? get errorKey => _errorKey;

  Future<void> load() async {
    _isLoading = true;
    _errorKey = null;
    notifyListeners();
    try {
      _times = await _api.fetchSalalahTimes();
    } on AppException catch (e) {
      _errorKey = e.messageKey;
    } catch (_) {
      _errorKey = 'errUnknown';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
