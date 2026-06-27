import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../data/models/token_pair.dart';

/// Persists JWTs in the platform secure store (Keychain / Keystore).
class TokenStore {
  TokenStore(this._storage);

  final FlutterSecureStorage _storage;

  static const _kAccess = 'sf_access_token';
  static const _kRefresh = 'sf_refresh_token';

  String? _accessCache;

  /// In-memory access token for the interceptor's hot path.
  String? get access => _accessCache;

  Future<void> save(TokenPair pair) async {
    _accessCache = pair.accessToken;
    await _storage.write(key: _kAccess, value: pair.accessToken);
    await _storage.write(key: _kRefresh, value: pair.refreshToken);
  }

  Future<void> setAccess(String token) async {
    _accessCache = token;
    await _storage.write(key: _kAccess, value: token);
  }

  Future<String?> readAccess() async {
    _accessCache ??= await _storage.read(key: _kAccess);
    return _accessCache;
  }

  Future<String?> readRefresh() => _storage.read(key: _kRefresh);

  Future<bool> hasSession() async => (await readRefresh()) != null;

  Future<void> clear() async {
    _accessCache = null;
    await _storage.delete(key: _kAccess);
    await _storage.delete(key: _kRefresh);
  }
}
