# BoiShelf - Feature-First Architecture with BLoC Refactoring Guide

## Overview

Your project has been started on a comprehensive refactoring to use **Clean Architecture with Feature-First Structure and BLoC State Management**. This document explains the pattern and guides you through completing the refactoring for all features.

---

## Project Structure

```
lib/
├── core/
│   ├── utils/
│   │   ├── exceptions.dart       # Custom exceptions
│   │   ├── failures.dart         # Failure cases for Result type
│   │   └── result.dart           # Result<T> for error handling
│   ├── config/
│   ├── constants/
│   └── services/
├── features/
│   ├── auth/                      # ✅ COMPLETED
│   │   ├── data/
│   │   │   ├── datasources/       # Remote API calls
│   │   │   ├── models/            # Map JSON to Entities
│   │   │   └── repositories/      # Repository implementation
│   │   ├── domain/
│   │   │   ├── entities/          # Business logic objects
│   │   │   ├── repositories/      # Repository interface
│   │   │   └── usecases/          # Business logic (Login, Signup, Logout)
│   │   └── presentation/
│   │       ├── bloc/              # BLoC, Events, States
│   │       ├── pages/
│   │       └── widgets/
│   ├── home/                      # 🟡 PARTIALLY COMPLETED
│   ├── explore/                   # 🔴 TO DO
│   ├── profile/                   # 🔴 TO DO
│   ├── saved/                     # 🔴 TO DO
│   └── [other features]/
├── main.dart
└── injection_container.dart       # Service locator setup

```

---

## Architecture Layers Explained

### 1. **Domain Layer** (Business Logic)
- **Entities**: Pure Dart objects that represent business concepts (no dependencies)
- **Repositories**: Abstract interfaces defining what data operations are needed
- **UseCases**: Business logic rules (e.g., LoginUseCase, GetBooksUseCase)

### 2. **Data Layer** (Implementation)
- **Models**: JSON-serializable objects that map API responses to Entities
- **DataSources**: Remote (Supabase) and Local (Cache) data fetching
- **Repositories**: Implementations of domain repositories, handling errors

### 3. **Presentation Layer** (UI)
- **BLoC**: State management using events and states
- **Events**: User actions (e.g., LoginRequested, FetchBooksRequested)
- **States**: UI states (e.g., Loading, Success, Error)
- **Pages**: Screens using BLoC
- **Widgets**: Reusable UI components

---

## How to Implement a New Feature

Follow this pattern for **Explore**, **Profile**, and **Saved** features.

### Step 1: Create Domain Layer

**File**: `lib/features/[feature]/domain/entities/[entity_name]_entity.dart`

```dart
import 'package:equatable/equatable.dart';

class BookEntity extends Equatable {
  final String id;
  final String title;
  // ... other fields
  
  const BookEntity({
    required this.id,
    required this.title,
  });

  @override
  List<Object?> get props => [id, title];
}
```

**File**: `lib/features/[feature]/domain/repositories/[feature]_repository.dart`

```dart
import 'package:book/features/explore/domain/entities/book_entity.dart';

abstract class ExploreRepository {
  Future<List<BookEntity>> searchBooks(String query);
  Future<BookEntity> getBookDetails(String bookId);
}
```

**File**: `lib/features/[feature]/domain/usecases/[usecase_name].dart`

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
    try {
      final books = await repository.searchBooks(query);
      return Success(books);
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

### Step 2: Create Data Layer

**File**: `lib/features/[feature]/data/models/[model_name]_model.dart`

```dart
import 'package:book/features/explore/domain/entities/book_entity.dart';
import 'package:json_annotation/json_annotation.dart';

part '[model_name]_model.g.dart';

@JsonSerializable()
class BookModel {
  final String id;
  final String title;
  
  BookModel({required this.id, required this.title});

  factory BookModel.fromJson(Map<String, dynamic> json) =>
      _$BookModelFromJson(json);

  Map<String, dynamic> toJson() => _$BookModelToJson(this);

  BookEntity toEntity() => BookEntity(
    id: id,
    title: title,
  );
}
```

**File**: `lib/features/[feature]/data/datasources/[feature]_remote_data_source.dart`

```dart
import 'package:book/features/explore/data/models/book_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class ExploreRemoteDataSource {
  Future<List<BookModel>> searchBooks(String query);
  Future<BookModel> getBookDetails(String bookId);
}

class ExploreRemoteDataSourceImpl implements ExploreRemoteDataSource {
  final SupabaseClient supabaseClient;

  ExploreRemoteDataSourceImpl(this.supabaseClient);

  @override
  Future<List<BookModel>> searchBooks(String query) async {
    try {
      final response = await supabaseClient
          .from('books')
          .select()
          .ilike('book_name', '%$query%')
          .limit(20);
      
      return (response as List)
          .map((book) => BookModel.fromJson(book as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Search failed: $e');
    }
  }

  @override
  Future<BookModel> getBookDetails(String bookId) async {
    try {
      final response = await supabaseClient
          .from('books')
          .select()
          .eq('id', bookId)
          .single();
      
      return BookModel.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw Exception('Failed to get book details: $e');
    }
  }
}
```

**File**: `lib/features/[feature]/data/repositories/[feature]_repository_impl.dart`

```dart
import 'package:book/features/explore/data/datasources/explore_remote_data_source.dart';
import 'package:book/features/explore/domain/entities/book_entity.dart';
import 'package:book/features/explore/domain/repositories/explore_repository.dart';

class ExploreRepositoryImpl implements ExploreRepository {
  final ExploreRemoteDataSource remoteDataSource;

  ExploreRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<BookEntity>> searchBooks(String query) async {
    final models = await remoteDataSource.searchBooks(query);
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<BookEntity> getBookDetails(String bookId) async {
    final model = await remoteDataSource.getBookDetails(bookId);
    return model.toEntity();
  }
}
```

### Step 3: Create Presentation Layer (BLoC)

**File**: `lib/features/[feature]/presentation/bloc/[feature]_event.dart`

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

**File**: `lib/features/[feature]/presentation/bloc/[feature]_state.dart`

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

**File**: `lib/features/[feature]/presentation/bloc/[feature]_bloc.dart`

```dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:book/features/explore/domain/usecases/search_books_use_case.dart';
import 'package:book/features/explore/domain/usecases/get_book_details_use_case.dart';
import '[feature]_event.dart';
import '[feature]_state.dart';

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

### Step 4: Update `injection_container.dart`

Add your feature to the service locator:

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

getIt.registerSingleton<ExploreBloc>(
  ExploreBloc(
    searchBooksUseCase: getIt<SearchBooksUseCase>(),
    getBookDetailsUseCase: getIt<GetBookDetailsUseCase>(),
  ),
);
```

### Step 5: Update Pages to Use BLoC

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:book/injection_container.dart';
import 'package:book/features/explore/presentation/bloc/explore_bloc.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<ExploreBloc>(),
      child: BlocBuilder<ExploreBloc, ExploreState>(
        builder: (context, state) {
          return state.when(
            initial: () => const Center(child: Text('Search for books')),
            loading: () => const Center(child: CircularProgressIndicator()),
            searched: (books) => ListView.builder(
              itemCount: books.length,
              itemBuilder: (context, index) {
                final book = books[index];
                return ListTile(
                  title: Text(book.bookName),
                  subtitle: Text('৳ ${book.price}'),
                );
              },
            ),
            details: (book) => _buildBookDetails(book),
            error: (message) => Center(child: Text('Error: $message')),
          );
        },
      ),
    );
  }

  Widget _buildBookDetails(BookEntity book) {
    // Build your book details UI here
    return SingleChildScrollView(
      child: Column(
        children: [
          Image.network(book.imageUrls.first),
          Text(book.bookName),
          Text('৳ ${book.price}'),
        ],
      ),
    );
  }
}
```

---

## Features to Complete

### 🔴 EXPLORE Feature
- Domain Entities: `BookEntity`, `SearchFilterEntity`
- UseCases: `SearchBooksUseCase`, `GetBookDetailsUseCase`, `ApplyFiltersUseCase`
- Data: Remote datasource for search and filters
- Presentation: Search screen with BLoC

### 🔴 PROFILE Feature
- Domain Entities: `UserProfileEntity`
- UseCases: `GetUserProfileUseCase`, `UpdateUserProfileUseCase`, `GetUserListingsUseCase`
- Data: Remote datasource for profile operations
- Presentation: Profile screen, edit profile, listings screen with BLoC

### 🔴 SAVED Feature
- Domain Entities: `SavedBookEntity`
- UseCases: `GetSavedBooksUseCase`, `RemoveSavedBookUseCase`
- Data: Remote datasource for saved books
- Presentation: Saved books list with BLoC

### 🟡 CHECKOUT Feature (Optional)
- Domain Entities: `OrderEntity`, `CartItemEntity`
- UseCases: For checkout operations
- Data: Datasource for order creation
- Presentation: Checkout flow with BLoC

---

## Key Principles

1. **Separation of Concerns**: Each layer has a specific responsibility
2. **Dependency Inversion**: High-level modules depend on abstractions, not concretions
3. **Testability**: Each layer can be tested independently
4. **Reusability**: UseCases and Repository interfaces can be used in multiple places
5. **Error Handling**: Use `Result<T>` for consistent error handling

---

## Common Patterns

### Error Handling Pattern

```dart
result.when(
  success: (data) {
    // Handle success
    emit(SuccessState(data));
  },
  failure: (failure) {
    // Handle failure
    emit(ErrorState(failure.message));
  },
);
```

### BLoC Event Handler Pattern

```dart
Future<void> _onEventRequested(
  EventRequested event,
  Emitter<State> emit,
) async {
  emit(Loading());
  final result = await useCase(event.param);
  
  result.when(
    success: (data) => emit(SuccessState(data)),
    failure: (failure) => emit(ErrorState(failure.message)),
  );
}
```

---

## Next Steps

1. ✅ Auth Feature - COMPLETED
2. 🟡 Home Feature - PARTIALLY COMPLETED (add BLoC pages)
3. 🔴 Complete Explore Feature using the pattern
4. 🔴 Complete Profile Feature using the pattern
5. 🔴 Complete Saved Feature using the pattern
6. Update main.dart to use injection_container
7. Generate JSON serialization code: `flutter pub run build_runner build`

---

## Useful Commands

```bash
# Generate code (JSON serialization, etc)
flutter pub run build_runner build

# Clean generated files
flutter pub run build_runner clean

# Run tests
flutter test
```

---

## References

- [Flutter BLoC Documentation](https://bloclibrary.dev/)
- [Clean Architecture by Uncle Bob](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html)
- [Equatable Package](https://pub.dev/packages/equatable)
- [GetIt Service Locator](https://pub.dev/packages/get_it)
