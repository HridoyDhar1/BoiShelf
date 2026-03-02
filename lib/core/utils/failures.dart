import 'package:equatable/equatable.dart';

sealed class Failure extends Equatable {
  final String message;
  const Failure({required this.message});

  @override
  List<Object?> get props => [message];

  T when<T>({
    required T Function(String message) authFailure,
    required T Function(String message) networkFailure,
    required T Function(String message) serverFailure,
    required T Function(String message) cacheFailure,
    required T Function(String message) unknownFailure,
  }) {
    return switch (this) {
      AuthFailure(:final message) => authFailure(message),
      NetworkFailure(:final message) => networkFailure(message),
      ServerFailure(:final message) => serverFailure(message),
      CacheFailure(:final message) => cacheFailure(message),
      UnknownFailure(:final message) => unknownFailure(message),
    };
  }
}

class AuthFailure extends Failure {
  const AuthFailure({required String message}) : super(message: message);
}

class NetworkFailure extends Failure {
  const NetworkFailure({required String message}) : super(message: message);
}

class ServerFailure extends Failure {
  const ServerFailure({required String message}) : super(message: message);
}

class CacheFailure extends Failure {
  const CacheFailure({required String message}) : super(message: message);
}

class UnknownFailure extends Failure {
  const UnknownFailure({required String message}) : super(message: message);
}
