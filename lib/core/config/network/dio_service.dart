import 'package:dio/dio.dart';
import '../flavor/flavor_config.dart';

/// A thin wrapper around [Dio] exposing typed verb helpers.
class DioService {
  final Dio _dio;
  final CancelToken _cancelToken;

  DioService({
    Dio? dioClient,
    BaseOptions? options,
    Iterable<Interceptor>? interceptors,
  })  : _dio = dioClient ??
            Dio(
              options ??
                  BaseOptions(
                    baseUrl: FlavorConfig.instance.baseUrl,
                    connectTimeout: const Duration(seconds: 30),
                    receiveTimeout: const Duration(seconds: 30),
                    sendTimeout: const Duration(seconds: 60),
                    headers: {
                      'content-type': 'application/json',
                      'accept': 'application/json',
                    },
                  ),
            ),
        _cancelToken = CancelToken() {
    if (interceptors != null) {
      _dio.interceptors.addAll(interceptors);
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

  void cancelRequests({CancelToken? cancelToken}) {
    if (cancelToken == null) {
      _cancelToken.cancel('Cancelled');
    } else {
      cancelToken.cancel();
    }
  }
}
