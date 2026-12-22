import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  final int? statusCode;

  const Failure(this.message, {this.statusCode});

  @override
  List<Object?> get props => [message, statusCode];
}

// 1. Server Failure (Maps from ServerException)
class ServerFailure extends Failure {
  const ServerFailure(super.message, {super.statusCode});
}

// 2. Cache Failure (Maps from CacheException)
class CacheFailure extends Failure {
  const CacheFailure(super.message);
}