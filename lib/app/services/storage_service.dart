import 'dart:convert';
import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';
import '../models/kurs_model.dart';

class StorageService extends GetxService {
  static const String settingsBoxName = 'settings';
  static const String cacheBoxName = 'cache';

  static const String _darkModeKey = 'is_dark_mode';
  static const String _favoritesKey = 'favorites';
  static const String _baseCurrencyKey = 'base_currency';
  static const String _currenciesCacheKey = 'currencies_cache';
  static const String _ratesCachePrefix = 'rates_cache_';
  static const String _ratesTimePrefix = 'rates_time_';

  Box get _settingsBox => Hive.box(settingsBoxName);
  Box get _cacheBox => Hive.box(cacheBoxName);

  bool get isDarkMode => _settingsBox.get(_darkModeKey, defaultValue: false) as bool;

  Future<void> setDarkMode(bool value) async {
    await _settingsBox.put(_darkModeKey, value);
  }

  String get baseCurrency =>
      _settingsBox.get(_baseCurrencyKey, defaultValue: 'USD') as String;

  Future<void> setBaseCurrency(String code) async {
    await _settingsBox.put(_baseCurrencyKey, code);
  }

  List<String> getFavorites() {
    final raw = _settingsBox.get(_favoritesKey, defaultValue: <String>[]);
    if (raw is List) {
      return raw.map((e) => e.toString()).toList();
    }
    return <String>[];
  }

  Future<void> saveFavorites(List<String> favorites) async {
    await _settingsBox.put(_favoritesKey, favorites);
  }

  Future<void> saveCurrenciesCache(Map<String, String> currencies) async {
    await _cacheBox.put(_currenciesCacheKey, jsonEncode(currencies));
  }

  Map<String, String> getCurrenciesCache() {
    final raw = _cacheBox.get(_currenciesCacheKey);
    if (raw is String && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        return decoded.map((key, value) => MapEntry(key, value.toString()));
      } catch (_) {
        return {};
      }
    }
    return {};
  }

  Future<void> saveRatesCache(KursResponse data) async {
    await _cacheBox.put('$_ratesCachePrefix${data.base}', jsonEncode(data.toJson()));
    await _cacheBox.put(
      '$_ratesTimePrefix${data.base}',
      DateTime.now().toIso8601String(),
    );
  }

  KursResponse? getRatesCache(String base) {
    final raw = _cacheBox.get('$_ratesCachePrefix$base');
    if (raw is String && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        return KursResponse.fromJson(decoded);
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  DateTime? getRatesCacheTime(String base) {
    final raw = _cacheBox.get('$_ratesTimePrefix$base');
    if (raw is String && raw.isNotEmpty) {
      return DateTime.tryParse(raw);
    }
    return null;
  }
}
