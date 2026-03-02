import 'package:book/features/home/domain/entities/book_entity.dart';

abstract class HomeRepository {
  Future<List<BookEntity>> getBooks({int limit = 300});
  Future<List<SellerEntity>> getTopSellers();
  Future<void> toggleBookmark(String userId, String bookId, String bookName);
  Future<Set<String>> getBookmarks(String userId);
}
