import 'package:book/features/home/domain/entities/book_entity.dart';
import 'package:book/features/home/domain/repositories/home_repository.dart';
import 'package:book/core/utils/exceptions.dart';
import 'package:book/core/utils/failures.dart';
import 'package:book/core/utils/result.dart';

class GetBooksUseCase with _Base {
  final HomeRepository repository;

  GetBooksUseCase(this.repository);

  Future<Result<List<BookEntity>>> call({int limit = 300}) async {
    try {
      final books = await repository.getBooks(limit: limit);
      return Success(books);
    } catch (e) {
      return FailureResult(_handleError(e));
    }
  }
}

class GetTopSellersUseCase with _Base {
  final HomeRepository repository;

  GetTopSellersUseCase(this.repository);

  Future<Result<List<SellerEntity>>> call() async {
    try {
      final sellers = await repository.getTopSellers();
      return Success(sellers);
    } catch (e) {
      return FailureResult(_handleError(e));
    }
  }
}

class ToggleBookmarkUseCase with _Base {
  final HomeRepository repository;

  ToggleBookmarkUseCase(this.repository);

  Future<Result<void>> call(
    String userId,
    String bookId,
    String bookName,
  ) async {
    try {
      await repository.toggleBookmark(userId, bookId, bookName);
      return Success(null);
    } catch (e) {
      return FailureResult(_handleError(e));
    }
  }
}

mixin _Base {
  Failure _handleError(Object error) {
    if (error is NetworkException) {
      return NetworkFailure(message: error.message);
    } else if (error is ServerException) {
      return ServerFailure(message: error.message);
    }
    return UnknownFailure(message: 'An unexpected error occurred');
  }
}
