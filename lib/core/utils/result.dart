import 'package:book/core/utils/failures.dart' as domain_failures;

sealed class Result<T> {
  const Result();

  R when<R>({
    required R Function(T data) success,
    required R Function(domain_failures.Failure failure) onFailure,
  }) {
    return switch (this) {
      Success<T>(:final data) => success(data),
      FailureResult<T>(:final failure) => onFailure(failure),
    };
  }

  R? whenOrNull<R>({
    R Function(T data)? success,
    R Function(domain_failures.Failure failure)? onFailure,
  }) {
    return switch (this) {
      Success<T>(:final data) => success?.call(data),
      FailureResult<T>(:final failure) => onFailure?.call(failure),
    };
  }
}

class Success<T> extends Result<T> {
  final T data;
  const Success(this.data);
}

class FailureResult<T> extends Result<T> {
  final domain_failures.Failure failure;
  const FailureResult(this.failure);
}
