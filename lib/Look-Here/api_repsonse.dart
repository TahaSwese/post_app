//THIS IS IN THE CORE/CONFIG/NETWORK

import 'package:json_annotation/json_annotation.dart';

import 'package:allyhr/core/exceptions/exceptions.dart';
import 'package:allyhr/core/resources/json_readers.dart';
import 'package:allyhr/core/resources/type_def.dart';
import 'package:allyhr/core/localization/app_l10n.dart';

part 'api_response.g.dart';

/// Every DeviseHR endpoint wraps its payload in the same envelope:
/// `{ data, success, isPending, message, code, errorCode, invalidFields,
/// jwt, refreshToken }`.
///
/// `success: false` is a *business* failure carrying a human-readable
/// [message] — it arrives with HTTP 200, so it has to be checked explicitly
/// rather than left to Dio's status handling.
@JsonSerializable(genericArgumentFactories: true)
class ApiResponse<T> {
  final T? data;
  @JsonKey(fromJson: readTrue)
  final bool success;
  @JsonKey(fromJson: readTrue)
  final bool isPending;
  final String? message;
  final String? code;
  @JsonKey(fromJson: readInt)
  final int errorCode;
  @JsonKey(fromJson: _invalidFields)
  final List<String> invalidFields;

  /// Some endpoints (login, refresh) return a fresh token pair at the envelope
  /// level as well as inside `data`.
  final String? jwt;
  final String? refreshToken;

  const ApiResponse({
    this.data,
    required this.success,
    this.isPending = false,
    this.message,
    this.code,
    this.errorCode = 0,
    this.invalidFields = const [],
    this.jwt,
    this.refreshToken,
  });

  /// [parse] converts the raw `data` node; it is skipped when `data` is null,
  /// and when there is no [parse] the node is not read at all.
  factory ApiResponse.fromMap(
    RepositoryMap map,
    T Function(Object data)? parse,
  ) => parse == null
      ? _$ApiResponseFromJson<T>(
          {...map}..remove('data'),
          (_) => throw StateError('no data parser'),
        )
      : _$ApiResponseFromJson<T>(map, (raw) => parse(raw as Object));

  /// Returns [data] — which may be null — or throws when the envelope says
  /// the call failed.
  ///
  /// [unwrap] for calls whose answer may legitimately carry no `data`: a
  /// workflow action, a delete, an optional section. Reading `.data` straight
  /// off the envelope skips `success`, so a business failure sent with HTTP
  /// 200 showed as an empty screen or a silent "saved"; this is the same
  /// read with that check in it.
  T? checked() {
    if (!success) {
      throw ServerException(
        message ?? L10n.current.errorOperationFailed,
        code: errorCode == 0 ? null : errorCode,
        key: code,
      );
    }
    return data;
  }

  /// Returns [data], or throws the typed exception the envelope describes.
  ///
  /// Data sources call this so a `success: false` body fails the same way a
  /// non-2xx status would, and the repository's existing `try/catch` maps both
  /// to the same [Failure].
  T unwrap() {
    if (!success) {
      throw ServerException(
        message ?? L10n.current.errorOperationFailed,
        code: errorCode == 0 ? null : errorCode,
        key: code,
      );
    }
    final value = data;
    if (value == null) {
      throw ServerException(message ?? L10n.current.errorIncompleteResponse);
    }
    return value;
  }
}

/// `invalidFields` as the server lists them. A lazy cast, like the read it
/// replaced: a stray non-string fails where it is used, not here.
List<String> _invalidFields(Object? value) =>
    (value as List<dynamic>?)?.cast<String>() ?? const [];
