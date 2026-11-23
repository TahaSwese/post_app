import 'package:equatable/equatable.dart';

abstract class AppException extends Equatable implements Exception {
  final String message;
  final int? statusCode;

  const AppException(this.message, [this.statusCode]);

  @override
  List<Object?> get props => [message, statusCode];
}

class ServerException extends AppException {
  final String? key;
  const ServerException([super.message = 'Server Error', super.statusCode, this.key]);
}

class NetworkException extends AppException {
  final NetworkProblem? problem;
  const NetworkException([super.message = 'No Internet Connection', this.problem]);
}

class CacheException extends AppException {
  const CacheException([super.message = 'Cache Error']);
}

class UnknownException extends AppException {
  const UnknownException([super.message = 'Unknown Error']);
}

/// What kind of connection problem caused a network failure.
enum NetworkProblem { offline, slow }