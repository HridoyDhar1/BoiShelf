import 'package:equatable/equatable.dart';
import 'package:book/features/home/domain/entities/book_entity.dart';

sealed class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object?> get props => [];
}

class HomeInitial extends HomeState {
  const HomeInitial();
}

class HomeLoading extends HomeState {
  const HomeLoading();
}

class BooksLoaded extends HomeState {
  final List<BookEntity> books;

  const BooksLoaded(this.books);

  @override
  List<Object?> get props => [books];
}

class SellersLoaded extends HomeState {
  final List<SellerEntity> sellers;

  const SellersLoaded(this.sellers);

  @override
  List<Object?> get props => [sellers];
}

class BookmarkToggled extends HomeState {
  final String bookId;

  const BookmarkToggled(this.bookId);

  @override
  List<Object?> get props => [bookId];
}

class BookmarksLoaded extends HomeState {
  final Set<String> bookmarkIds;

  const BookmarksLoaded(this.bookmarkIds);

  @override
  List<Object?> get props => [bookmarkIds];
}

class HomeError extends HomeState {
  final String message;

  const HomeError(this.message);

  @override
  List<Object?> get props => [message];
}
