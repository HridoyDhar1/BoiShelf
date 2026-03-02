import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:book/features/auth/domain/usecases/login_use_case.dart';
import 'package:book/features/auth/domain/usecases/signup_use_case.dart';
import 'package:book/features/auth/domain/usecases/logout_use_case.dart';
import 'package:book/core/utils/failures.dart' as failures;
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase loginUseCase;
  final SignupUseCase signupUseCase;
  final LogoutUseCase logoutUseCase;

  AuthBloc({
    required this.loginUseCase,
    required this.signupUseCase,
    required this.logoutUseCase,
  }) : super(const AuthInitial()) {
    on<LoginRequested>(_onLoginRequested);
    on<SignupRequested>(_onSignupRequested);
    on<LogoutRequested>(_onLogoutRequested);
    on<InitiateAuthEvent>(_onInitiateAuth);
  }

  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    final result = await loginUseCase(event.email, event.password);

    result.when(
      success: (user) => emit(AuthSuccess(user)),
      onFailure: (failure) => emit(AuthFailure(_getFailureMessage(failure))),
    );
  }

  Future<void> _onSignupRequested(
    SignupRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    final result = await signupUseCase(event.email, event.password, event.name);

    result.when(
      success: (user) => emit(AuthSuccess(user)),
      onFailure: (failure) => emit(AuthFailure(_getFailureMessage(failure))),
    );
  }

  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    final result = await logoutUseCase();

    result.when(
      success: (_) => emit(const AuthLoggedOut()),
      onFailure: (failure) => emit(AuthFailure(_getFailureMessage(failure))),
    );
  }

  Future<void> _onInitiateAuth(
    InitiateAuthEvent event,
    Emitter<AuthState> emit,
  ) async {
    // Check if user is already authenticated
    // This can be extended to check current user from repository
  }

  String _getFailureMessage(failures.Failure failure) {
    return failure.when(
      authFailure: (message) => message,
      networkFailure: (message) => message,
      serverFailure: (message) => message,
      cacheFailure: (message) => message,
      unknownFailure: (message) => message,
    );
  }
}
