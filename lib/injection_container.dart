import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Features - Auth
import 'package:book/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:book/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:book/features/auth/domain/repositories/auth_repository.dart';
import 'package:book/features/auth/domain/usecases/login_use_case.dart';
import 'package:book/features/auth/domain/usecases/signup_use_case.dart';
import 'package:book/features/auth/domain/usecases/logout_use_case.dart';
import 'package:book/features/auth/presentation/bloc/auth_bloc.dart';

// Features - Home
import 'package:book/features/home/data/datasources/home_remote_data_source.dart';
import 'package:book/features/home/data/repositories/home_repository_impl.dart';
import 'package:book/features/home/domain/repositories/home_repository.dart';
import 'package:book/features/home/domain/usecases/get_books_use_case.dart';
import 'package:book/features/home/presentation/bloc/home_bloc.dart';

// Features - Explore (NOT IMPLEMENTED YET)
// import 'package:book/features/explore/data/datasources/explore_remote_data_source.dart';
// import 'package:book/features/explore/data/repositories/explore_repository_impl.dart';
// import 'package:book/features/explore/domain/repositories/explore_repository.dart';
// import 'package:book/features/explore/domain/usecases/search_books_use_case.dart';
// import 'package:book/features/explore/domain/usecases/get_book_details_use_case.dart';
// import 'package:book/features/explore/presentation/bloc/explore_bloc.dart';

// Features - Profile (NOT IMPLEMENTED YET)
// import 'package:book/features/profile/data/datasources/profile_remote_data_source.dart';
// import 'package:book/features/profile/data/repositories/profile_repository_impl.dart';
// import 'package:book/features/profile/domain/repositories/profile_repository.dart';
// import 'package:book/features/profile/domain/usecases/get_user_profile_use_case.dart';
// import 'package:book/features/profile/domain/usecases/update_user_profile_use_case.dart';
// import 'package:book/features/profile/presentation/bloc/profile_bloc.dart';

// Features - Saved (NOT IMPLEMENTED YET)
// import 'package:book/features/saved/data/datasources/saved_remote_data_source.dart';
// import 'package:book/features/saved/data/repositories/saved_repository_impl.dart';
// import 'package:book/features/saved/domain/repositories/saved_repository.dart';
// import 'package:book/features/saved/domain/usecases/get_saved_books_use_case.dart';
// import 'package:book/features/saved/presentation/bloc/saved_bloc.dart';

final getIt = GetIt.instance;

Future<void> setupServiceLocator() async {
  // Supabase Client
  final supabaseClient = Supabase.instance.client;

  // ===================== AUTH FEATURE =====================
  // Data sources
  getIt.registerSingleton<AuthRemoteDataSource>(
    AuthRemoteDataSourceImpl(supabaseClient),
  );

  // Repositories
  getIt.registerSingleton<AuthRepository>(
    AuthRepositoryImpl(getIt<AuthRemoteDataSource>()),
  );

  // Use cases
  getIt.registerSingleton<LoginUseCase>(LoginUseCase(getIt<AuthRepository>()));
  getIt.registerSingleton<SignupUseCase>(
    SignupUseCase(getIt<AuthRepository>()),
  );
  getIt.registerSingleton<LogoutUseCase>(
    LogoutUseCase(getIt<AuthRepository>()),
  );

  // BLoCs
  getIt.registerSingleton<AuthBloc>(
    AuthBloc(
      loginUseCase: getIt<LoginUseCase>(),
      signupUseCase: getIt<SignupUseCase>(),
      logoutUseCase: getIt<LogoutUseCase>(),
    ),
  );

  // ===================== HOME FEATURE =====================
  // Data sources
  getIt.registerSingleton<HomeRemoteDataSource>(
    HomeRemoteDataSourceImpl(supabaseClient),
  );

  // Repositories
  getIt.registerSingleton<HomeRepository>(
    HomeRepositoryImpl(getIt<HomeRemoteDataSource>()),
  );

  // Use cases
  getIt.registerSingleton<GetBooksUseCase>(
    GetBooksUseCase(getIt<HomeRepository>()),
  );
  // TODO: Implement GetTopSellersUseCase and ToggleBookmarkUseCase
  getIt.registerSingleton<GetTopSellersUseCase>(
    GetTopSellersUseCase(getIt<HomeRepository>()),
  );
  getIt.registerSingleton<ToggleBookmarkUseCase>(
    ToggleBookmarkUseCase(getIt<HomeRepository>()),
  );

  // BLoCs
  getIt.registerSingleton<HomeBloc>(
    HomeBloc(
      getBooksUseCase: getIt<GetBooksUseCase>(),
      getTopSellersUseCase: getIt<GetTopSellersUseCase>(),
      toggleBookmarkUseCase: getIt<ToggleBookmarkUseCase>(),
    ),
  );

  // ===================== EXPLORE FEATURE =====================
  // TODO: Implement Explore Feature BLoC
  // getIt.registerSingleton<ExploreRemoteDataSource>(
  //   ExploreRemoteDataSourceImpl(supabaseClient),
  // );
  // getIt.registerSingleton<ExploreRepository>(
  //   ExploreRepositoryImpl(getIt<ExploreRemoteDataSource>()),
  // );
  // getIt.registerSingleton<SearchBooksUseCase>(
  //   SearchBooksUseCase(getIt<ExploreRepository>()),
  // );
  // getIt.registerSingleton<GetBookDetailsUseCase>(
  //   GetBookDetailsUseCase(getIt<ExploreRepository>()),
  // );
  // getIt.registerSingleton<ExploreBloc>(
  //   ExploreBloc(
  //     searchBooksUseCase: getIt<SearchBooksUseCase>(),
  //     getBookDetailsUseCase: getIt<GetBookDetailsUseCase>(),
  //   ),
  // );

  // ===================== PROFILE FEATURE =====================
  // TODO: Implement Profile Feature BLoC
  // getIt.registerSingleton<ProfileRemoteDataSource>(
  //   ProfileRemoteDataSourceImpl(supabaseClient),
  // );
  // getIt.registerSingleton<ProfileRepository>(
  //   ProfileRepositoryImpl(getIt<ProfileRemoteDataSource>()),
  // );
  // getIt.registerSingleton<GetUserProfileUseCase>(
  //   GetUserProfileUseCase(getIt<ProfileRepository>()),
  // );
  // getIt.registerSingleton<UpdateUserProfileUseCase>(
  //   UpdateUserProfileUseCase(getIt<ProfileRepository>()),
  // );
  // getIt.registerSingleton<ProfileBloc>(
  //   ProfileBloc(
  //     getUserProfileUseCase: getIt<GetUserProfileUseCase>(),
  //     updateUserProfileUseCase: getIt<UpdateUserProfileUseCase>(),
  //   ),
  // );

  // ===================== SAVED FEATURE =====================
  // TODO: Implement Saved Feature BLoC
  // getIt.registerSingleton<SavedRemoteDataSource>(
  //   SavedRemoteDataSourceImpl(supabaseClient),
  // );
  // getIt.registerSingleton<SavedRepository>(
  //   SavedRepositoryImpl(getIt<SavedRemoteDataSource>()),
  // );
  // getIt.registerSingleton<GetSavedBooksUseCase>(
  //   GetSavedBooksUseCase(getIt<SavedRepository>()),
  // );
  // getIt.registerSingleton<SavedBloc>(
  //   SavedBloc(getSavedBooksUseCase: getIt<GetSavedBooksUseCase>()),
  // );
}
