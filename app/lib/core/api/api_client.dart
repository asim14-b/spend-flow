import 'package:dio/dio.dart';

import 'token_store.dart';

/// Base URL of the FastAPI backend.
///
/// Override at build/run time, e.g.:
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8000/api/v1
///
/// Defaults assume a local backend:
///   • Android emulator  → 10.0.2.2 maps to the host's localhost
///   • iOS simulator / web / desktop → 127.0.0.1
const String _defaultBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:8000/api/v1',
);

/// Wraps a configured [Dio] with a Bearer-token + silent-refresh interceptor.
class ApiClient {
  ApiClient(this._tokens, {String? baseUrl, void Function()? onSessionExpired})
      : _onSessionExpired = onSessionExpired {
    dio = Dio(BaseOptions(
      baseUrl: baseUrl ?? _defaultBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      contentType: 'application/json',
    ));
    dio.interceptors.add(_authInterceptor());
  }

  late final Dio dio;
  final TokenStore _tokens;
  final void Function()? _onSessionExpired;

  bool _refreshing = false;

  static const _noAuthPaths = {
    '/auth/login',
    '/auth/signup',
    '/auth/refresh',
    '/auth/forgot-pin',
  };

  InterceptorsWrapper _authInterceptor() => InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (!_noAuthPaths.contains(options.path)) {
            final token = await _tokens.readAccess();
            if (token != null) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          handler.next(options);
        },
        onError: (e, handler) async {
          final isAuthCall = _noAuthPaths.contains(e.requestOptions.path);
          if (e.response?.statusCode == 401 && !isAuthCall && !_refreshing) {
            final refreshed = await _tryRefresh();
            if (refreshed) {
              try {
                final clone = await _retry(e.requestOptions);
                return handler.resolve(clone);
              } catch (_) {/* fall through to error */}
            } else {
              _onSessionExpired?.call();
            }
          }
          handler.next(e);
        },
      );

  Future<bool> _tryRefresh() async {
    final refresh = await _tokens.readRefresh();
    if (refresh == null) return false;
    _refreshing = true;
    try {
      // Bare Dio so this request itself isn't intercepted.
      final res = await Dio(BaseOptions(baseUrl: dio.options.baseUrl)).post(
        '/auth/refresh',
        data: {'refresh_token': refresh},
      );
      final newAccess = res.data['access_token'] as String?;
      if (newAccess == null) return false;
      await _tokens.setAccess(newAccess);
      return true;
    } on DioException {
      return false;
    } finally {
      _refreshing = false;
    }
  }

  Future<Response<dynamic>> _retry(RequestOptions options) {
    return dio.request(
      options.path,
      data: options.data,
      queryParameters: options.queryParameters,
      options: Options(method: options.method, headers: options.headers),
    );
  }
}
