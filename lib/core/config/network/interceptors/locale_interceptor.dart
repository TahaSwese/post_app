import 'package:dio/dio.dart';

import '../../../resources/l10n.dart';

class LocaleInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['Accept-Language'] = L10n.current.localeName;
    handler.next(options);
  }
}