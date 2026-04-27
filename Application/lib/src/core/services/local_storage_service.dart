import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  LocalStorageService(this._preferences);

  static const sessionKey = 'session';
  static const cartKey = 'cart';
  static const wishlistKey = 'wishlist';
  static const searchHistoryKey = 'search_history';
  static const recentViewedKey = 'recent_viewed';
  static const themeModeKey = 'theme_mode';
  static const profileSeedAddressesKey = 'profile_seed_addresses';
  static const profileSeedOrdersKey = 'profile_seed_orders';
  static const profileCachedOrdersKey = 'profile_cached_orders';
  static const listingQueryKey = 'listing_query';

  final SharedPreferences _preferences;

  String? getString(String key) => _preferences.getString(key);

  Future<void> setString(String key, String value) =>
      _preferences.setString(key, value);

  List<String> getStringList(String key) =>
      _preferences.getStringList(key) ?? <String>[];

  Future<void> setStringList(String key, List<String> value) =>
      _preferences.setStringList(key, value);

  Future<void> remove(String key) => _preferences.remove(key);

  Map<String, dynamic>? getJsonMap(String key) {
    final raw = _preferences.getString(key);
    if (raw == null) {
      return null;
    }
    return Map<String, dynamic>.from(jsonDecode(raw) as Map);
  }

  Future<void> setJsonMap(String key, Map<String, dynamic> value) =>
      _preferences.setString(key, jsonEncode(value));

  List<Map<String, dynamic>> getJsonList(String key) {
    final raw = _preferences.getString(key);
    if (raw == null) {
      return <Map<String, dynamic>>[];
    }
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
  }

  Future<void> setJsonList(String key, List<Map<String, dynamic>> value) =>
      _preferences.setString(key, jsonEncode(value));
}
