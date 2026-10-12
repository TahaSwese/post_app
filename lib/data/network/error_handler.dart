import 'package:dio/dio.dart';
import 'failure.dart';

class ErrorHandler implements Exception {
  late Failure failure;

  ErrorHandler.handle(dynamic error) {
    if (error is DioException) {
      failure = _handleDioError(error);
    } else if (error is Failure) {
      failure = error;
    } else {
      failure = Failure(-1, error.toString());
    }
  }

  Failure _handleDioError(DioException error) {
    if (error.type == DioExceptionType.connectionError) {
      return Failure(-1, "No internet connection");
    }
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return Failure(408, "Connection timeout");
    }

    final statusCode = error.response?.statusCode ?? -1;
    final message = error.response?.data?['message'] ??
        error.response?.statusMessage ??
        error.message ??
        "Something went wrong";

    return Failure(statusCode, message.toString());
  }
}
