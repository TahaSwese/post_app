//THIS IS IN THE CORE/EXEPTIONS

import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';

import 'package:allyhr/core/exceptions/app_exception.dart';
import 'package:allyhr/core/exceptions/exceptions.dart';
import 'package:allyhr/core/localization/app_l10n.dart';

/// Turns a transport failure into the typed exception a repository maps to a
/// `Failure`.
///
/// **The server's own message wins.** DeviseHR answers a refusal with a 400
/// and an envelope that explains it — "هذا المبلغ يتجاوز ما يمكن لهذا الموظف
/// اقتراضه. حده الأقصى 36000.00 LYD" — already in the caller's language and
/// naming the actual figure. Every datasource used to drop that on the floor
/// and show "a server error occurred", which tells the user nothing and sends
/// them to support for an answer they had been handed.
///
/// When nothing came back at all, the message is about the CONNECTION — no
/// internet, or too slow to finish — never "a server error occurred", which
/// on a Wi-Fi with no internet sent people hunting for a fault on our side.
/// The general line is left for a response with no message in it.
AppException apiError(DioException e) {
  final status = e.response?.statusCode;
  final body = e.response?.data;

  // The envelope is `{ data, success, message, code, … }`. Blank messages are
  // treated as absent — the server sends `message: ""` on success-shaped
  // errors, and an empty flash is worse than a general one.
  final raw = body is Map ? body['message'] : null;
  final serverMessage = raw is String && raw.trim().isNotEmpty
      ? raw.trim()
      : null;

  // The envelope's `code` is the error key the server raised, not a number.
  final rawKey = body is Map ? body['code'] : null;
  final serverKey = rawKey is String && rawKey.trim().isNotEmpty
      ? rawKey.trim()
      : null;

  // 401 is a problem with the SESSION: the token is missing, expired or
  // refused. It stays an AuthException, which is what the renew-or-sign-out
  // path keys on.
  if (status == 401) {
    return AuthException(
      serverMessage ?? L10n.current.errorSessionExpiredShort,
    );
  }

  // 403 is a problem with the PERSON: signed in, and not allowed to do this
  // one thing. It used to be lumped in with 401 and so told somebody their
  // session had expired — sending them to sign in again over something
  // signing in again cannot fix.
  //
  // Its own exception, and not a ServerException, because a refusal is not a
  // breakage: a screen that catches this should hide the thing rather than
  // show an error over a list the reader is perfectly entitled to see. See
  // ForbiddenFailure.
  if (status == 403) {
    return ForbiddenException(
      serverMessage ?? L10n.current.errorNotAuthorised,
      key: serverKey,
    );
  }

  // No response at all: the trouble is between the phone and the server, and
  // the user should hear about their connection, not about our server.
  if (e.response == null) {
    final problem = networkProblemOf(e);
    if (problem != null) {
      return NetworkException(switch (problem) {
        NetworkProblem.offline => L10n.current.errorNoInternet,
        NetworkProblem.slow => L10n.current.errorSlowConnection,
      }, problem: problem);
    }
    if (e.type == DioExceptionType.connectionError) {
      // Connected, and the server's address refused us: it is down.
      return ServerException(L10n.current.errorConnectFailed);
    }
  }

  return ServerException(
    serverMessage ?? L10n.current.errorServerGeneral,
    code: status,
    key: serverKey,
  );
}

/// What kind of connection trouble [e] is, or null when it is not one.
///
/// Dio only types a failure as `connectionError` when the socket fails while
/// CONNECTING. Everything after that — a TLS handshake a captive portal cut
/// short, a connection reset mid-answer — arrives as `unknown` with the real
/// cause in [DioException.error], and used to fall through to "a server error
/// occurred". That is the Wi-Fi-with-no-internet case, so the cause is read.
NetworkProblem? networkProblemOf(DioException e) {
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
    // The answer arrived; decoding it was what ran long.
    case DioExceptionType.transformTimeout:
      return null;
  }

  final cause = e.error;
  if (cause is TimeoutException) return NetworkProblem.slow;
  if (cause is SocketException) {
    if (cause.message.contains('timed out')) return NetworkProblem.slow;
    // Refused outright: the network works and the server is not listening.
    // Its own message, not "check your internet".
    if (_refused.contains(cause.osError?.errorCode)) return null;
    return NetworkProblem.offline;
  }
  // A handshake that never finished: on a hotel or café Wi-Fi the portal
  // answers in the server's place and the TLS goes nowhere.
  if (cause is TlsException) return NetworkProblem.offline;
  // "Connection closed before full header was received" and the like.
  if (cause is HttpException) return NetworkProblem.offline;
  // A connectionError with nothing behind it is still a connection error.
  return e.type == DioExceptionType.connectionError
      ? NetworkProblem.offline
      : null;
}

/// ECONNREFUSED on Linux/Android (111), and on iOS/macOS (61).
const _refused = {61, 111};
