import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';

import 'package:post_app/core/exceptions/app_exception.dart';
import 'package:post_app/core/resources/l10n.dart';

/// Turns a [DioException] into the typed exception a repository maps to a
/// [Failure].
///
/// The server's own message wins when present. When nothing came back at all,
/// the message is about the CONNECTION — not "a server error occurred".
AppException apiError(DioException e) {
  final status = e.response?.statusCode;
  final body = e.response?.data;

  // Try to extract a message from the response body.
  final raw = body is Map ? body['message'] : null;
  final serverMessage =
      raw is String && raw.trim().isNotEmpty ? raw.trim() : null;

  // No response at all: the trouble is between the phone and the server.
  if (e.response == null) {
    final problem = _networkProblemOf(e);
    if (problem != null) {
      return NetworkException(
        switch (problem) {
          NetworkProblem.offline => L10n.current.errorNoInternet,
          NetworkProblem.slow => L10n.current.errorSlowConnection,
        },
        problem,
      );
    }
    if (e.type == DioExceptionType.connectionError) {
      return ServerException(L10n.current.errorConnectFailed);
    }
  }

  return ServerException(
    serverMessage ?? L10n.current.errorServerGeneral,
    status,
  );
}

/// What kind of connection trouble [e] is, or null when it is not one.
NetworkProblem? _networkProblemOf(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
      return NetworkProblem.slow;
    case DioExceptionType.connectionError:
    case DioExceptionType.unknown:
      break;
    case DioExceptionType.badResponse:
    case DioExceptionType.badCertificate:
    case DioExceptionType.cancel:
    case DioExceptionType.transformTimeout:
      return null;
  }

  final cause = e.error;
  if (cause is TimeoutException) return NetworkProblem.slow;
  if (cause is SocketException) {
    if (cause.message.contains('timed out')) return NetworkProblem.slow;
    if (_refused.contains(cause.osError?.errorCode)) return null;
    return NetworkProblem.offline;
  }
  if (cause is TlsException) return NetworkProblem.offline;
  if (cause is HttpException) return NetworkProblem.offline;
  return e.type == DioExceptionType.connectionError
      ? NetworkProblem.offline
      : null;
}

const _refused = {61, 111};