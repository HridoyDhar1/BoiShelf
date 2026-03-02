import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:book/features/home/domain/usecases/get_books_use_case.dart'
    show GetBooksUseCase, GetTopSellersUseCase, ToggleBookmarkUseCase;
import 'home_event.dart';
import 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final GetBooksUseCase getBooksUseCase;
  final GetTopSellersUseCase getTopSellersUseCase;
  final ToggleBookmarkUseCase toggleBookmarkUseCase;

  HomeBloc({
    required this.getBooksUseCase,
    required this.getTopSellersUseCase,
    required this.toggleBookmarkUseCase,
  }) : super(const HomeInitial()) {
    on<FetchBooksRequested>(_onFetchBooksRequested);
    on<FetchTopSellersRequested>(_onFetchTopSellersRequested);
    on<ToggleBookmarkRequested>(_onToggleBookmarkRequested);
  }

  Future<void> _onFetchBooksRequested(
    FetchBooksRequested event,
    Emitter<HomeState> emit,
  ) async {
    emit(const HomeLoading());
    final result = await getBooksUseCase();

    result.when(
      success: (books) => emit(BooksLoaded(books)),
      onFailure: (failure) => emit(HomeError(failure.message)),
    );
  }

  Future<void> _onFetchTopSellersRequested(
    FetchTopSellersRequested event,
    Emitter<HomeState> emit,
  ) async {
    emit(const HomeLoading());
    final result = await getTopSellersUseCase();

    result.when(
      success: (sellers) => emit(SellersLoaded(sellers)),
      onFailure: (failure) => emit(HomeError(failure.message)),
    );
  }

  Future<void> _onToggleBookmarkRequested(
    ToggleBookmarkRequested event,
    Emitter<HomeState> emit,
  ) async {
    // Get current user ID from auth
    // Then toggle the bookmark
    // emit(BookmarkToggled(event.bookId));
  }
}
