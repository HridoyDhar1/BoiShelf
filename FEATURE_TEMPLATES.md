# Feature Implementation Templates

These are ready-to-use templates for the remaining features. Copy and modify as needed.

---

## Explore Feature - Domain Layer Template

### `lib/features/explore/domain/entities/book_entity.dart`

Already exists in your project, but here's the clean version:

```dart
import 'package:equatable/equatable.dart';

class BookEntity extends Equatable {
  final String id;
  final String bookName;
  final double price;
  final String description;
  final List<String> imageUrls;
  final String condition;
  final String category;
  final String location;
  final String sellerId;
  final String sellerName;
  final String? sellerImage;

  const BookEntity({
    required this.id,
    required this.bookName,
    required this.price,
    required this.description,
    required this.imageUrls,
    required this.condition,
    required this.category,
    required this.location,
    required this.sellerId,
    required this.sellerName,
    this.sellerImage,
  });

  @override
  List<Object?> get props => [
    id, bookName, price, description, imageUrls,
    condition, category, location, sellerId, sellerName,
  ];
}
```

### `lib/features/explore/domain/repositories/explore_repository.dart`

```dart
import 'package:book/features/explore/domain/entities/book_entity.dart';

abstract class ExploreRepository {
  Future<List<BookEntity>> searchBooks(String query);
  Future<BookEntity> getBookDetails(String bookId);
  Future<List<BookEntity>> filterBooks({
    String? category,
    double? minPrice,
    double? maxPrice,
    String? condition,
  });
}
```

### `lib/features/explore/domain/usecases/search_books_use_case.dart`

```dart
import 'package:book/features/explore/domain/entities/book_entity.dart';
import 'package:book/features/explore/domain/repositories/explore_repository.dart';
import 'package:book/core/utils/exceptions.dart';
import 'package:book/core/utils/failures.dart';
import 'package:book/core/utils/result.dart';

class SearchBooksUseCase with _Base {
  final ExploreRepository repository;

  SearchBooksUseCase(this.repository);

  Future<Result<List<BookEntity>>> call(String query) async {
    if (query.isEmpty) {
      return Failure(message: 'Search query cannot be empty');
    }
    
    try {
      final books = await repository.searchBooks(query);
      return Success(books);
    } catch (e) {
      return Failure(message: _handleError(e).message);
    }
  }
}

class GetBookDetailsUseCase with _Base {
  final ExploreRepository repository;

  GetBookDetailsUseCase(this.repository);

  Future<Result<BookEntity>> call(String bookId) async {
    try {
      final book = await repository.getBookDetails(bookId);
      return Success(book);
    } catch (e) {
      return Failure(message: _handleError(e).message);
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
```

---

## Profile Feature - Domain Layer Template

### `lib/features/profile/domain/entities/user_profile_entity.dart`

```dart
import 'package:equatable/equatable.dart';

class UserProfileEntity extends Equatable {
  final String userId;
  final String email;
  final String name;
  final String? imageUrl;
  final String? phoneNumber;
  final String? location;
  final String? bio;
  final double? rating;
  final int? totalSales;
  final DateTime? createdAt;

  const UserProfileEntity({
    required this.userId,
    required this.email,
    required this.name,
    this.imageUrl,
    this.phoneNumber,
    this.location,
    this.bio,
    this.rating,
    this.totalSales,
    this.createdAt,
  });

  @override
  List<Object?> get props => [
    userId, email, name, imageUrl, phoneNumber,
    location, bio, rating, totalSales, createdAt,
  ];
}

class UserListingEntity extends Equatable {
  final String id;
  final String bookName;
  final double price;
  final String imageUrl;

  const UserListingEntity({
    required this.id,
    required this.bookName,
    required this.price,
    required this.imageUrl,
  });

  @override
  List<Object?> get props => [id, bookName, price, imageUrl];
}
```

### `lib/features/profile/domain/repositories/profile_repository.dart`

```dart
import 'package:book/features/profile/domain/entities/user_profile_entity.dart';

abstract class ProfileRepository {
  Future<UserProfileEntity> getUserProfile(String userId);
  Future<void> updateUserProfile(UserProfileEntity profile);
  Future<List<UserListingEntity>> getUserListings(String userId);
  Future<void> deleteUserListing(String listingId);
}
```

### `lib/features/profile/domain/usecases/get_user_profile_use_case.dart`

```dart
import 'package:book/features/profile/domain/entities/user_profile_entity.dart';
import 'package:book/features/profile/domain/repositories/profile_repository.dart';
import 'package:book/core/utils/exceptions.dart';
import 'package:book/core/utils/failures.dart';
import 'package:book/core/utils/result.dart';

class GetUserProfileUseCase with _Base {
  final ProfileRepository repository;

  GetUserProfileUseCase(this.repository);

  Future<Result<UserProfileEntity>> call(String userId) async {
    try {
      final profile = await repository.getUserProfile(userId);
      return Success(profile);
    } catch (e) {
      return Failure(message: _handleError(e).message);
    }
  }
}

class UpdateUserProfileUseCase with _Base {
  final ProfileRepository repository;

  UpdateUserProfileUseCase(this.repository);

  Future<Result<void>> call(UserProfileEntity profile) async {
    try {
      await repository.updateUserProfile(profile);
      return Success(null);
    } catch (e) {
      return Failure(message: _handleError(e).message);
    }
  }
}

class GetUserListingsUseCase with _Base {
  final ProfileRepository repository;

  GetUserListingsUseCase(this.repository);

  Future<Result<List<UserListingEntity>>> call(String userId) async {
    try {
      final listings = await repository.getUserListings(userId);
      return Success(listings);
    } catch (e) {
      return Failure(message: _handleError(e).message);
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
```

---

## Saved Feature - Domain Layer Template

### `lib/features/saved/domain/entities/saved_book_entity.dart`

```dart
import 'package:equatable/equatable.dart';

class SavedBookEntity extends Equatable {
  final String bookId;
  final String bookName;
  final double price;
  final String description;
  final List<String> imageUrls;
  final String sellerId;
  final String sellerName;
  final DateTime savedAt;

  const SavedBookEntity({
    required this.bookId,
    required this.bookName,
    required this.price,
    required this.description,
    required this.imageUrls,
    required this.sellerId,
    required this.sellerName,
    required this.savedAt,
  });

  @override
  List<Object?> get props => [
    bookId, bookName, price, description, imageUrls,
    sellerId, sellerName, savedAt,
  ];
}
```

### `lib/features/saved/domain/repositories/saved_repository.dart`

```dart
import 'package:book/features/saved/domain/entities/saved_book_entity.dart';

abstract class SavedRepository {
  Future<List<SavedBookEntity>> getSavedBooks(String userId);
  Future<void> removeSavedBook(String userId, String bookId);
  Future<bool> isBookSaved(String userId, String bookId);
}
```

### `lib/features/saved/domain/usecases/get_saved_books_use_case.dart`

```dart
import 'package:book/features/saved/domain/entities/saved_book_entity.dart';
import 'package:book/features/saved/domain/repositories/saved_repository.dart';
import 'package:book/core/utils/exceptions.dart';
import 'package:book/core/utils/failures.dart';
import 'package:book/core/utils/result.dart';

class GetSavedBooksUseCase with _Base {
  final SavedRepository repository;

  GetSavedBooksUseCase(this.repository);

  Future<Result<List<SavedBookEntity>>> call(String userId) async {
    try {
      final books = await repository.getSavedBooks(userId);
      return Success(books);
    } catch (e) {
      return Failure(message: _handleError(e).message);
    }
  }
}

class RemoveSavedBookUseCase with _Base {
  final SavedRepository repository;

  RemoveSavedBookUseCase(this.repository);

  Future<Result<void>> call(String userId, String bookId) async {
    try {
      await repository.removeSavedBook(userId, bookId);
      return Success(null);
    } catch (e) {
      return Failure(message: _handleError(e).message);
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
```

---

## BLoC Event/State Templates

### Explore Feature - Events Template

`lib/features/explore/presentation/bloc/explore_event.dart`

```dart
import 'package:equatable/equatable.dart';

sealed class ExploreEvent extends Equatable {
  const ExploreEvent();

  @override
  List<Object?> get props => [];
}

class SearchBooksRequested extends ExploreEvent {
  final String query;

  const SearchBooksRequested(this.query);

  @override
  List<Object?> get props => [query];
}

class GetBookDetailsRequested extends ExploreEvent {
  final String bookId;

  const GetBookDetailsRequested(this.bookId);

  @override
  List<Object?> get props => [bookId];
}
```

### Explore Feature - States Template

`lib/features/explore/presentation/bloc/explore_state.dart`

```dart
import 'package:equatable/equatable.dart';
import 'package:book/features/explore/domain/entities/book_entity.dart';

sealed class ExploreState extends Equatable {
  const ExploreState();

  @override
  List<Object?> get props => [];
}

class ExploreInitial extends ExploreState {
  const ExploreInitial();
}

class ExploreLoading extends ExploreState {
  const ExploreLoading();
}

class BooksSearched extends ExploreState {
  final List<BookEntity> books;

  const BooksSearched(this.books);

  @override
  List<Object?> get props => [books];
}

class BookDetailsLoaded extends ExploreState {
  final BookEntity book;

  const BookDetailsLoaded(this.book);

  @override
  List<Object?> get props => [book];
}

class ExploreError extends ExploreState {
  final String message;

  const ExploreError(this.message);

  @override
  List<Object?> get props => [message];
}
```

### Explore Feature - BLoC Template

`lib/features/explore/presentation/bloc/explore_bloc.dart`

```dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:book/features/explore/domain/usecases/search_books_use_case.dart';
import 'package:book/features/explore/domain/usecases/get_book_details_use_case.dart';
import 'explore_event.dart';
import 'explore_state.dart';

class ExploreBloc extends Bloc<ExploreEvent, ExploreState> {
  final SearchBooksUseCase searchBooksUseCase;
  final GetBookDetailsUseCase getBookDetailsUseCase;

  ExploreBloc({
    required this.searchBooksUseCase,
    required this.getBookDetailsUseCase,
  }) : super(const ExploreInitial()) {
    on<SearchBooksRequested>(_onSearchBooksRequested);
    on<GetBookDetailsRequested>(_onGetBookDetailsRequested);
  }

  Future<void> _onSearchBooksRequested(
    SearchBooksRequested event,
    Emitter<ExploreState> emit,
  ) async {
    emit(const ExploreLoading());
    final result = await searchBooksUseCase(event.query);

    result.when(
      success: (books) => emit(BooksSearched(books)),
      failure: (failure) => emit(ExploreError(failure.message)),
    );
  }

  Future<void> _onGetBookDetailsRequested(
    GetBookDetailsRequested event,
    Emitter<ExploreState> emit,
  ) async {
    emit(const ExploreLoading());
    final result = await getBookDetailsUseCase(event.bookId);

    result.when(
      success: (book) => emit(BookDetailsLoaded(book)),
      failure: (failure) => emit(ExploreError(failure.message)),
    );
  }
}
```

---

## Update injection_container.dart Template

Add this section to your `injection_container.dart`:

```dart
// ===================== EXPLORE FEATURE =====================
getIt.registerSingleton<ExploreRemoteDataSource>(
  ExploreRemoteDataSourceImpl(supabaseClient),
);

getIt.registerSingleton<ExploreRepository>(
  ExploreRepositoryImpl(getIt<ExploreRemoteDataSource>()),
);

getIt.registerSingleton<SearchBooksUseCase>(
  SearchBooksUseCase(getIt<ExploreRepository>()),
);

getIt.registerSingleton<GetBookDetailsUseCase>(
  GetBookDetailsUseCase(getIt<ExploreRepository>()),
);

getIt.registerSingleton<ExploreBloc>(
  ExploreBloc(
    searchBooksUseCase: getIt<SearchBooksUseCase>(),
    getBookDetailsUseCase: getIt<GetBookDetailsUseCase>(),
  ),
);

// ===================== PROFILE FEATURE =====================
getIt.registerSingleton<ProfileRemoteDataSource>(
  ProfileRemoteDataSourceImpl(supabaseClient),
);

getIt.registerSingleton<ProfileRepository>(
  ProfileRepositoryImpl(getIt<ProfileRemoteDataSource>()),
);

getIt.registerSingleton<GetUserProfileUseCase>(
  GetUserProfileUseCase(getIt<ProfileRepository>()),
);

getIt.registerSingleton<UpdateUserProfileUseCase>(
  UpdateUserProfileUseCase(getIt<ProfileRepository>()),
);

getIt.registerSingleton<GetUserListingsUseCase>(
  GetUserListingsUseCase(getIt<ProfileRepository>()),
);

getIt.registerSingleton<ProfileBloc>(
  ProfileBloc(
    getUserProfileUseCase: getIt<GetUserProfileUseCase>(),
    updateUserProfileUseCase: getIt<UpdateUserProfileUseCase>(),
    getUserListingsUseCase: getIt<GetUserListingsUseCase>(),
  ),
);

// ===================== SAVED FEATURE =====================
getIt.registerSingleton<SavedRemoteDataSource>(
  SavedRemoteDataSourceImpl(supabaseClient),
);

getIt.registerSingleton<SavedRepository>(
  SavedRepositoryImpl(getIt<SavedRemoteDataSource>()),
);

getIt.registerSingleton<GetSavedBooksUseCase>(
  GetSavedBooksUseCase(getIt<SavedRepository>()),
);

getIt.registerSingleton<SavedBloc>(
  SavedBloc(
    getSavedBooksUseCase: getIt<GetSavedBooksUseCase>(),
  ),
);
```

---

## Page Implementation Template

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:book/injection_container.dart';
import 'package:book/features/explore/presentation/bloc/explore_bloc.dart';
import 'package:book/features/explore/presentation/bloc/explore_event.dart';
import 'package:book/features/explore/presentation/bloc/explore_state.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<ExploreBloc>(),
      child: const ExploreView(),
    );
  }
}

class ExploreView extends StatefulWidget {
  const ExploreView({Key? key}) : super(key: key);

  @override
  State<ExploreView> createState() => _ExploreViewState();
}

class _ExploreViewState extends State<ExploreView> {
  late TextEditingController searchController;

  @override
  void initState() {
    super.initState();
    searchController = TextEditingController();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Explore Books')),
      body: BlocListener<ExploreBloc, ExploreState>(
        listener: (context, state) {
          if (state is ExploreError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        child: BlocBuilder<ExploreBloc, ExploreState>(
          builder: (context, state) {
            return CustomScrollView(
              slivers: [
                SliverAppBar(
                  floating: true,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: TextField(
                      controller: searchController,
                      onChanged: (query) {
                        if (query.isNotEmpty) {
                          context.read<ExploreBloc>().add(
                            SearchBooksRequested(query),
                          );
                        }
                      },
                      decoration: InputDecoration(
                        hintText: 'Search books...',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                    ),
                  ),
                ),
                SliverFillRemaining(
                  child: _buildContent(state),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildContent(ExploreState state) {
    if (state is ExploreInitial) {
      return const Center(child: Text('Search for books'));
    } else if (state is ExploreLoading) {
      return const Center(child: CircularProgressIndicator());
    } else if (state is BooksSearched) {
      if (state.books.isEmpty) {
        return const Center(child: Text('No books found'));
      }
      return ListView.builder(
        itemCount: state.books.length,
        itemBuilder: (context, index) {
          final book = state.books[index];
          return ListTile(
            leading: Image.network(
              book.imageUrls.first,
              width: 50,
              height: 70,
              fit: BoxFit.cover,
            ),
            title: Text(book.bookName),
            subtitle: Text('৳ ${book.price}'),
            onTap: () {
              context.read<ExploreBloc>().add(
                GetBookDetailsRequested(book.id),
              );
            },
          );
        },
      );
    } else if (state is BookDetailsLoaded) {
      return _buildBookDetails(state.book);
    } else if (state is ExploreError) {
      return Center(child: Text('Error: ${state.message}'));
    }
    return const SizedBox();
  }

  Widget _buildBookDetails(BookEntity book) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.network(book.imageUrls.first),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(book.bookName, style: Theme.of(context).textTheme.headlineSmall),
                Text('৳ ${book.price}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Text(book.description),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
```

---

That's it! Use these templates to implement the remaining features.

**Steps:**
1. Copy the Domain templates first (Entities, Repository, UseCases)
2. Create Data Layer (Models, DataSources, Repository impl)
3. Create Presentation Layer (Events, States, BLoC)
4. Add to `injection_container.dart`
5. Create Pages using the template
6. Generate code: `flutter pub run build_runner build`
