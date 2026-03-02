import 'package:book/features/home/data/datasources/home_remote_data_source.dart';
import 'package:book/features/home/domain/entities/book_entity.dart';
import 'package:book/features/home/domain/repositories/home_repository.dart';

class HomeRepositoryImpl implements HomeRepository {
  final HomeRemoteDataSource remoteDataSource;

  HomeRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<BookEntity>> getBooks({int limit = 300}) async {
    final models = await remoteDataSource.getBooks(limit: limit);
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<List<SellerEntity>> getTopSellers() async {
    final models = await remoteDataSource.getTopSellers();
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<void> toggleBookmark(
    String userId,
    String bookId,
    String bookName,
  ) async {
    await remoteDataSource.toggleBookmark(userId, bookId, bookName);
  }

  @override
  Future<Set<String>> getBookmarks(String userId) async {
    return await remoteDataSource.getBookmarks(userId);
  }
}
