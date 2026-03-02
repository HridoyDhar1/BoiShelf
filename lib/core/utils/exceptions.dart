/// App exceptions
class AppException implements Exception {
  final String message;
  final String? code;

  AppException({required this.message, this.code});

  @override
  String toString() => message;
}

class AuthenticationException extends AppException {
  AuthenticationException({required String message, String? code})
    : super(message: message, code: code);
}

class NetworkException extends AppException {
  NetworkException({required String message, String? code})
    : super(message: message, code: code);
}

class ServerException extends AppException {
  ServerException({required String message, String? code})
    : super(message: message, code: code);
}

class CacheException extends AppException {
  CacheException({required String message, String? code})
    : super(message: message, code: code);
}
