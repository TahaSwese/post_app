import 'dart:async';

import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';

import 'package:allyhr/core/config/flavor/flavor_config.dart';

/// A thin wrapper around [Dio] exposing typed verb helpers and optional
/// response caching via `dio_cache_interceptor`.
class DioService {
  static BaseOptions get _defaultOptions => BaseOptions(
    baseUrl: FlavorConfig.instance.baseUrl,
    headers: {
      Headers.acceptHeader: Headers.jsonContentType,
      // Default only: LocaleInterceptor overwrites this per request with the
      // language actually on screen.
      'Accept-Language': 'ar',
    },
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
    // Without this an upload that stalls mid-body never times out — the
    // other two only cover reaching the server and hearing back from it.
    sendTimeout: const Duration(seconds: 60),
  );

  CacheOptions? get _defaultCacheOptions => cacheStore == null
      ? null
      : CacheOptions(
          store: cacheStore!,
          policy: CachePolicy.refreshForceCache,
          // 500 only. A cached **403** would replay the last successful
          // response to somebody whose role was just revoked — an
          // authorization bypass by cache. 401 is out for the same reason,
          // and 400 because replaying a validation error is simply wrong.
          // Dormant today (DI passes no cacheStore), which is exactly when
          // to fix it: this is configured and waiting for whoever adds
          // offline support.
          hitCacheOnErrorCodes: [500],
          maxStale: const Duration(days: 30),
          priority: CachePriority.normal,
          keyBuilder: CacheOptions.defaultCacheKeyBuilder,
          allowPostMethod: false,
        );

  final Dio _dio;
  final CacheOptions? globalCacheOptions;
  final CacheStore? cacheStore;
  final CancelToken _cancelToken;

  DioService({
    Dio? dioClient,
    BaseOptions? options,
    Iterable<Interceptor>? interceptors,
    HttpClientAdapter? httpClientAdapter,
    this.globalCacheOptions,
    this.cacheStore,
  }) : _dio = dioClient ?? Dio(options ?? _defaultOptions),
       _cancelToken = CancelToken() {
    final cacheOptions = globalCacheOptions ?? _defaultCacheOptions;
    if (cacheOptions != null) {
      _dio.interceptors.add(DioCacheInterceptor(options: cacheOptions));
    }
    if (interceptors != null) {
      _dio.interceptors.addAll(interceptors);
    }
    if (httpClientAdapter != null) _dio.httpClientAdapter = httpClientAdapter;
  }

  void addInterceptors(Iterable<Interceptor> interceptors) {
    _dio.interceptors.addAll(interceptors);
  }

  void cancelRequests({CancelToken? cancelToken}) {
    if (cancelToken == null) {
      _cancelToken.cancel('Cancelled');
    } else {
      cancelToken.cancel();
    }
  }

  Future<Response<T>> get<T>(
    String endpoint, {
    Object? data,
    Map<String, dynamic>? queryParams,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _dio.get<T>(
      endpoint,
      data: data,
      queryParameters: queryParams,
      options: options,
      cancelToken: cancelToken ?? _cancelToken,
    );
  }

  Future<Response<T>> post<T>(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParams,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _dio.post<T>(
      endpoint,
      data: data,
      queryParameters: queryParams,
      options: options,
      cancelToken: cancelToken ?? _cancelToken,
    );
  }

  Future<Response<T>> put<T>(
    String endpoint, {
    dynamic data,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _dio.put<T>(
      endpoint,
      data: data,
      options: options,
      cancelToken: cancelToken ?? _cancelToken,
    );
  }

  Future<Response<T>> patch<T>(
    String endpoint, {
    dynamic data,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _dio.patch<T>(
      endpoint,
      data: data,
      options: options,
      cancelToken: cancelToken ?? _cancelToken,
    );
  }

  Future<Response<T>> delete<T>(
    String endpoint, {
    dynamic data,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _dio.delete<T>(
      endpoint,
      data: data,
      options: options,
      cancelToken: cancelToken ?? _cancelToken,
    );
  }

  Future<Response<T>> request<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    Options? options,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) {
    return _dio.request<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      cancelToken: cancelToken ?? _cancelToken,
      options: options,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );
  }
}
