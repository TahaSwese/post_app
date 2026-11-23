import 'dart:developer' as developer;
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

Interceptor buildLoggerInterceptor() {
  final redact = HttpLogRedactor();

  return PrettyDioLogger(
    enabled: kDebugMode,
    requestHeader: true,
    requestBody: true,
    responseBody: true,
    responseHeader: false,
    error: true,
    compact: true,
    maxWidth: 100,
    logPrint: (line) {
      final out = redact('$line');
      if (out != null) developer.log(out, name: 'http');
    },
  );
}

class HttpLogRedactor {
  bool _inAuthValue = false;
  static final RegExp _fieldStart = RegExp(r'^[╔╟╚]');
  static final RegExp _continuation = RegExp(r'^║');
  static final RegExp _authField = RegExp(
    r'^[╔╟╚]\s*Authorization\s*:',
    caseSensitive: false,
  );

  String? call(String line) {
    final trimmed = line.trimLeft();

    if (_fieldStart.hasMatch(trimmed)) {
      _inAuthValue = _authField.hasMatch(trimmed);
      if (_inAuthValue) {
        return '${line.substring(0, line.indexOf(trimmed[0]) + 1)} Authorization: …redacted';
      }
      return _mask(line);
    }

    if (_inAuthValue && _continuation.hasMatch(trimmed)) return null;

    return _mask(line);
  }

  String _mask(String line) {
    var out = line.replaceAllMapped(
      RegExp(r'(Bearer\s+)([\w-]+\.[\w-]+\.)[\w-]+', caseSensitive: false),
      (m) => '${m[1]}${m[2]}…redacted',
    );

    out = out.replaceAllMapped(
      RegExp(r'''("?\w*[Pp]assword"?\s*:\s*)("[^"]*"|'[^']*'|[^,\s}]+)'''),
      (m) => '${m[1]}…redacted',
    );

    return out;
  }
}