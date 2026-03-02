# BLoC Quick Reference Guide

## Common Patterns for BoiShelf

---

## 1. Using BLoC in a Widget

### Basic Pattern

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

class ExploreView extends StatelessWidget {
  const ExploreView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ExploreBloc, ExploreState>(
      builder: (context, state) {
        if (state is ExploreInitial) {
          return const Center(child: Text('Search for books'));
        } else if (state is ExploreLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is BooksSearched) {
          return ListView.builder(
            itemCount: state.books.length,
            itemBuilder: (context, index) {
              final book = state.books[index];
              return ListTile(
                title: Text(book.bookName),
                subtitle: Text('৳ ${book.price}'),
              );
            },
          );
        } else if (state is ExploreError) {
          return Center(child: Text('Error: ${state.message}'));
        }
        return const SizedBox();
      },
    );
  }
}
```

### With Listener (for side effects like navigation)

```dart
BlocListener<AuthBloc, AuthState>(
  listener: (context, state) {
    if (state is AuthSuccess) {
      Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false);
    } else if (state is AuthFailure) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.message)),
      );
    }
  },
  child: BlocBuilder<AuthBloc, AuthState>(
    builder: (context, state) {
      // Build UI based on state
    },
  ),
)
```

---

## 2. Emitting Events from the UI

### From a Button

```dart
TextButton(
  onPressed: () {
    context.read<AuthBloc>().add(
          LoginRequested(
            email: emailController.text,
            password: passwordController.text,
          ),
        );
  },
  child: const Text('Login'),
)
```

### From a Search TextField

```dart
TextField(
  onChanged: (query) {
    if (query.isNotEmpty) {
      context.read<ExploreBloc>().add(
            SearchBooksRequested(query),
          );
    }
  },
  hintText: 'Search books...',
)
```

### On Widget Init

```dart
class MyWidget extends StatefulWidget {
  const MyWidget({Key? key}) : super(key: key);

  @override
  State<MyWidget> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<MyWidget> {
  @override
  void initState() {
    super.initState();
    // Fetch data when widget initializes
    context.read<HomeBloc>().add(const FetchBooksRequested());
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        // Build UI
      },
    );
  }
}
```

---

## 3. Creating a New Event Handler in BLoC

### In the BLoC Class

```dart
class MyBloc extends Bloc<MyEvent, MyState> {
  MyBloc({required this.myUseCase}) : super(const MyInitial()) {
    on<MyEventRequested>(_onMyEventRequested);  // Register handler
  }

  final MyUseCase myUseCase;

  // Handler method
  Future<void> _onMyEventRequested(
    MyEventRequested event,
    Emitter<MyState> emit,
  ) async {
    emit(const MyLoading());  // Emit loading state
    
    final result = await myUseCase(event.param);

    result.when(
      success: (data) => emit(MySuccess(data)),
      failure: (failure) => emit(MyError(failure.message)),
    );
  }
}
```

---

## 4. Error Handling

### In UseCase

```dart
class MyUseCase with _Base {
  final MyRepository repository;

  MyUseCase(this.repository);

  Future<Result<MyEntity>> call(String param) async {
    try {
      final entity = await repository.getData(param);
      return Success(entity);
    } catch (e) {
      return Failure(message: _handleError(e).message);
    }
  }
}

mixin _Base {
  Failure _handleError(Object error) {
    if (error is NetworkException) {
      return NetworkFailure(message: 'No internet connection');
    } else if (error is ServerException) {
      return ServerFailure(message: 'Server error occurred');
    }
    return UnknownFailure(message: 'Unknown error');
  }
}
```

### In DataSource

```dart
class MyRemoteDataSourceImpl implements MyRemoteDataSource {
  @override
  Future<MyModel> getData(String id) async {
    try {
      final response = await supabaseClient
          .from('my_table')
          .select()
          .eq('id', id)
          .single();
      
      return MyModel.fromJson(response as Map<String, dynamic>);
    } on PostgrestException catch (e) {
      throw ServerException(message: e.message);
    } catch (e) {
      throw Exception('Failed to fetch data: $e');
    }
  }
}
```

---

## 5. Multiple BLoCs in One Screen

```dart
class MyScreen extends StatelessWidget {
  const MyScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => getIt<HomeBloc>()),
        BlocProvider(create: (context) => getIt<ProfileBloc>()),
        BlocProvider(create: (context) => getIt<SavedBloc>()),
      ],
      child: const MyScreenView(),
    );
  }
}

class MyScreenView extends StatelessWidget {
  const MyScreenView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, homeState) {
          return BlocBuilder<ProfileBloc, ProfileState>(
            builder: (context, profileState) {
              // Use both states
              return Column(
                children: [
                  // UI using homeState
                  // UI using profileState
                ],
              );
            },
          );
        },
      ),
    );
  }
}
```

---

## 6. Testing BLoC

### Unit Testing

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';

void main() {
  group('AuthBloc', () {
    late AuthBloc authBloc;
    late MockLoginUseCase mockLoginUseCase;

    setUp(() {
      mockLoginUseCase = MockLoginUseCase();
      authBloc = AuthBloc(
        loginUseCase: mockLoginUseCase,
        signupUseCase: MockSignupUseCase(),
        logoutUseCase: MockLogoutUseCase(),
      );
    });

    tearDown(() => authBloc.close());

    test('initial state is AuthInitial', () {
      expect(authBloc.state, equals(const AuthInitial()));
    });

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthSuccess] when login succeeds',
      build: () {
        when(mockLoginUseCase(any, any)).thenAnswer(
          (_) async => Success(testUser),
        );
        return authBloc;
      },
      act: (bloc) => bloc.add(
        const LoginRequested(email: 'test@example.com', password: 'password'),
      ),
      expect: () => [
        const AuthLoading(),
        AuthSuccess(testUser),
      ],
    );
  });
}
```

---

## 7. State Management Best Practices

### ✅ DO

```dart
// Good: Clear event with specific data
class SearchBookRequested extends BookEvent {
  final String query;
  const SearchBookRequested(this.query);
}

// Good: Sealed classes for exhaustive checking
sealed class BookEvent extends Equatable {
  const BookEvent();
}

// Good: Handle each state separately
if (state is BookLoading) { ... }
else if (state is BookLoaded) { ... }
else if (state is BookError) { ... }
```

### ❌ DON'T

```dart
// Bad: Generic event
class UpdateRequested extends BookEvent {}

// Bad: Normal classes without sealed/abstract
class BookEvent extends Equatable {}

// Bad: Not handling all states
if (state is BookLoaded) { ... }
else { ... }  // Unclear what this handles
```

---

## 8. Common State Patterns

### Pattern 1: Simple Success/Error

```dart
sealed class SimpleState extends Equatable {
  const SimpleState();
}

class SimpleInitial extends SimpleState {
  const SimpleInitial();
  @override
  List<Object?> get props => [];
}

class SimpleLoading extends SimpleState {
  const SimpleLoading();
  @override
  List<Object?> get props => [];
}

class SimpleSuccess<T> extends SimpleState {
  final T data;
  const SimpleSuccess(this.data);
  @override
  List<Object?> get props => [data];
}

class SimpleError extends SimpleState {
  final String message;
  const SimpleError(this.message);
  @override
  List<Object?> get props => [message];
}
```

### Pattern 2: With Pagination

```dart
class PaginatedState extends Equatable {
  final List<Item> items;
  final int currentPage;
  final bool isLoading;
  final String? error;

  const PaginatedState({
    required this.items,
    required this.currentPage,
    required this.isLoading,
    this.error,
  });

  @override
  List<Object?> get props => [items, currentPage, isLoading, error];

  // Copy with helper for easy updates
  PaginatedState copyWith({
    List<Item>? items,
    int? currentPage,
    bool? isLoading,
    String? error,
  }) {
    return PaginatedState(
      items: items ?? this.items,
      currentPage: currentPage ?? this.currentPage,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}
```

---

## 9. Dependency Injection Quick Ref

### Register in injection_container.dart

```dart
// Singleton - created once
getIt.registerSingleton<MyBloc>(MyBloc(...));

// Lazy Singleton - created on first use
getIt.registerLazySingleton<MyBloc>(() => MyBloc(...));

// Factory - created every time
getIt.registerFactory<MyBloc>(() => MyBloc(...));
```

### Use Anywhere

```dart
// In BlocProvider
BlocProvider(create: (_) => getIt<MyBloc>())

// In code
final myBloc = getIt<MyBloc>();
```

---

## 10. Common Mistakes to Avoid

| Mistake | Problem | Solution |
|---------|---------|----------|
| Not closing BLoC | Memory leak | Use `BlocProvider` or call `.close()` |
| Emitting same state | No rebuild | Emit new state instance |
| Forgetting `mounted` check | Crash after unmount | Check if `mounted` before setState |
| Calling BLoC in build | Recreates every frame | Call in `initState` or listener |
| Not using Result type | Poor error handling | Always use `Result<T>` in UseCases |
| Circular dependencies | Build fails | Use abstract repositories |
| Skipping Equatable | Performance issues | Always extend Equatable in entities/states |

---

## Quick Decision Tree

```
Need to fetch data?
  ├─ Yes → Create UseCase
  │   └─ Create Repository interface
  │       └─ Create RemoteDataSource
  │
Need to show loading/success/error?
  ├─ Yes → Create BLoC with Event/State
  │   └─ Emit states in event handlers
  │
Need to navigate?
  ├─ Yes → Use BlocListener
  │   └─ Listen for specific states
  │
Need to show snackbar?
  ├─ Yes → Use BlocListener
  │   └─ Show in listener callback
```

---

For detailed examples, see:
- `lib/features/auth/` - Complete Auth feature
- `lib/features/home/` - Home feature with BLoC
- `REFACTORING_GUIDE.md` - Full implementation guide
