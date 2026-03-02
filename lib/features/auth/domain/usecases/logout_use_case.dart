import 'package:book/features/auth/domain/repositories/auth_repository.dart';
import 'package:book/core/utils/exceptions.dart';
import 'package:book/core/utils/failures.dart';
import 'package:book/core/utils/result.dart';

class LogoutUseCase with _Base {
  final AuthRepository repository;

  LogoutUseCase(this.repository);

  Future<Result<void>> call() async {
    try {
      await repository.logout();
      return Success(null);
    } catch (e) {
      return FailureResult(_handleError(e));
    }
  }
}

mixin _Base {
  Failure _handleError(Object error) {
    if (error is AuthenticationException) {
      return AuthFailure(message: error.message);
    } else if (error is NetworkException) {
      return NetworkFailure(message: error.message);
    } else if (error is ServerException) {
      return ServerFailure(message: error.message);
    }
    return UnknownFailure(message: 'An unexpected error occurred');
  }
}
