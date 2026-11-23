import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  final int? code;

  const Failure(this.message, [this.code]);

  @override
  List<Object?> get props => [message, code];
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Server Failure', super.code]);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Network Failure', super.code]);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Cache Failure', super.code]);
}

class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'Unknown Failure', super.code]);
}
