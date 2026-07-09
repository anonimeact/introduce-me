import 'package:shared_preferences/shared_preferences.dart';

import 'tour_storage.dart';

/// Default [TourStorage] backed by SharedPreferences.
class SharedPrefsTourStorage implements TourStorage {
  SharedPrefsTourStorage({SharedPreferences? prefs}) : _prefs = prefs;

  SharedPreferences? _prefs;
  static const _prefix = 'introduceme_tour_completed_';

  Future<SharedPreferences> get _instance async =>
      _prefs ??= await SharedPreferences.getInstance();

  @override
  Future<bool> isTourCompleted(String tourId) async {
    final prefs = await _instance;
    return prefs.getBool('$_prefix$tourId') ?? false;
  }

  @override
  Future<void> markTourCompleted(String tourId) async {
    final prefs = await _instance;
    await prefs.setBool('$_prefix$tourId', true);
  }

  @override
  Future<void> resetTour(String tourId) async {
    final prefs = await _instance;
    await prefs.remove('$_prefix$tourId');
  }

  @override
  Future<void> resetAll() async {
    final prefs = await _instance;
    final keys = prefs
        .getKeys()
        .where((key) => key.startsWith(_prefix))
        .toList(growable: false);
    for (final key in keys) {
      await prefs.remove(key);
    }
  }
}
