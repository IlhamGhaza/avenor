import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

import '../config/app_config.dart';
import '../services/server_clock.dart';

/// Token/session delegate used by [ApiClient] without coupling to storage.
abstract interface class AuthTokenProvider {
  Future<String?> getAccessToken();
  Future<String?> getOrganizationId();
  Future<String?> refreshAccessToken();
  Future<void> onSessionInvalidated();
}

/// Configured [Dio] client with AVENOR's interceptor chain (ADR-008):
/// Request ID → Auth → Organization → Client headers → ServerClock →
/// Single-flight 401 refresh.
class ApiClient {
  ApiClient({
    required AppConfig config,
    required AuthTokenProvider authProvider,
    required ServerClock serverClock,
    String languageCode = 'en',
    Dio? dio,
    HttpClientAdapter? adapter,
  })  : _authProvider = authProvider,
        _serverClock = serverClock,
        _languageCode = languageCode,
        _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: config.apiBaseUrl.toString(),
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 30),
                sendTimeout: const Duration(seconds: 30),
                headers: const {'Accept': 'application/json'},
              ),
            ) {
    if (adapter != null) {
      _dio.httpClientAdapter = adapter;
    }
    _dio.interceptors.add(_AvenorInterceptor(
      config: config,
      authProvider: _authProvider,
      serverClock: _serverClock,
      languageCode: () => _languageCode,
      retryClient: _dio,
    ));
  }

  final Dio _dio;
  final AuthTokenProvider _authProvider;
  final ServerClock _serverClock;
  String _languageCode;

  Dio get raw => _dio;

  void setLanguage(String code) {
    _languageCode = code;
  }
}

class _AvenorInterceptor extends Interceptor {
  _AvenorInterceptor({
    required this.config,
    required this.authProvider,
    required this.serverClock,
    required this.languageCode,
    required this.retryClient,
  });

  final AppConfig config;
  final AuthTokenProvider authProvider;
  final ServerClock serverClock;
  final String Function() languageCode;
  final Dio retryClient;

  static const _uuid = Uuid();
  Future<String?>? _refreshInFlight;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    options.headers['X-Request-Id'] ??= _uuid.v4();
    options.headers['Accept-Language'] = languageCode();
    options.headers['X-Client-App'] = config.flavor.wireValue;
    options.headers['X-Client-Version'] = config.appVersion;
    options.headers['X-Client-Platform'] = _platformName();

    final isAuthOrMe = options.path.startsWith('/v1/auth/') ||
        options.path == '/v1/me' ||
        options.path.startsWith('/v1/me/');

    final token = await authProvider.getAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    if (!isAuthOrMe) {
      final orgId = await authProvider.getOrganizationId();
      if (orgId != null && orgId.isNotEmpty) {
        options.headers['X-Organization-Id'] = orgId;
      }
    }

    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    serverClock.updateFromHttpDate(response.headers.value('date'));
    handler.next(response);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final response = err.response;
    if (response != null) {
      serverClock.updateFromHttpDate(response.headers.value('date'));
    }

    final isTokenExpired = response?.statusCode == 401 &&
        _errorCode(response?.data) == 'TOKEN_EXPIRED';
    final alreadyRetried = err.requestOptions.extra['_retried'] == true;

    if (isTokenExpired && !alreadyRetried) {
      final newToken = await _singleFlightRefresh();
      if (newToken != null && newToken.isNotEmpty) {
        final retryOpts = err.requestOptions;
        retryOpts.extra['_retried'] = true;
        retryOpts.headers['Authorization'] = 'Bearer $newToken';
        try {
          final retried = await retryClient.fetch<dynamic>(retryOpts);
          return handler.resolve(retried);
        } on DioException catch (retryErr) {
          return handler.next(retryErr);
        }
      } else {
        await authProvider.onSessionInvalidated();
      }
    } else if (response?.statusCode == 401 &&
        _errorCode(response?.data) == 'REFRESH_TOKEN_REUSED') {
      await authProvider.onSessionInvalidated();
    }

    handler.next(err);
  }

  Future<String?> _singleFlightRefresh() {
    final existing = _refreshInFlight;
    if (existing != null) return existing;

    final completer = Completer<String?>();
    _refreshInFlight = completer.future;

    authProvider.refreshAccessToken().then((token) {
      completer.complete(token);
    }).catchError((Object _) {
      completer.complete(null);
    }).whenComplete(() {
      _refreshInFlight = null;
    });

    return completer.future;
  }

  String? _errorCode(Object? data) {
    if (data is Map) {
      final err = data['error'];
      if (err is Map) return err['code'] as String?;
    }
    return null;
  }

  String _platformName() {
    if (Platform.isIOS) return 'ios';
    return 'android';
  }
}
