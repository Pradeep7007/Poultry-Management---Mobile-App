import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden in main');
});

class LocalStorage {
  final SharedPreferences _prefs;
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  LocalStorage(this._prefs);

  static const _tokenKey = 'auth_token';
  String? _cachedToken;

  Future<void> init() async {
    _cachedToken = await _secureStorage.read(key: _tokenKey);
  }

  Future<void> saveToken(String token) async {
    _cachedToken = token;
    await _secureStorage.write(key: _tokenKey, value: token);
  }

  String? getToken() {
    return _cachedToken;
  }

  Future<void> removeToken() async {
    _cachedToken = null;
    await _secureStorage.delete(key: _tokenKey);
  }
}

final localStorageProvider = Provider<LocalStorage>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return LocalStorage(prefs);
});
