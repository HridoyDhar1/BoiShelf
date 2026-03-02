import 'package:equatable/equatable.dart';

sealed class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

class FetchBooksRequested extends HomeEvent {
  const FetchBooksRequested();
}

class FetchTopSellersRequested extends HomeEvent {
  const FetchTopSellersRequested();
}

class ToggleBookmarkRequested extends HomeEvent {
  final String bookId;
  final String bookName;

  const ToggleBookmarkRequested({required this.bookId, required this.bookName});

  @override
  List<Object?> get props => [bookId, bookName];
}

class FetchBookmarksRequested extends HomeEvent {
  final String userId;

  const FetchBookmarksRequested(this.userId);

  @override
  List<Object?> get props => [userId];
}
