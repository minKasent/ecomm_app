import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/auth_repository.dart';
import '../../../core/utils/logger.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository authRepository;

  AuthBloc({required this.authRepository}) : super(const AuthInitial()) {
    on<LoginRequested>(_onLoginRequested);
    on<RegisterRequested>(_onRegisterRequested);
    on<LogoutRequested>(_onLogoutRequested);
    on<CheckAuthStatus>(_onCheckAuthStatus);
    on<ResetPasswordRequested>(_onResetPasswordRequested);
    on<UpdateProfileRequested>(_onUpdateProfileRequested);
  }

  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    AppLogger.i('Login attempt for: ${event.email}');

    final result = await authRepository.login(event.email, event.password);

    result.fold(
      (failure) {
        AppLogger.e('Login failed: ${failure.message}');
        emit(AuthError(failure.message));
      },
      (user) {
        AppLogger.i('Login successful for: ${user.email}');
        emit(AuthAuthenticated(user));
      },
    );
  }

  Future<void> _onRegisterRequested(
    RegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    AppLogger.i('Register attempt for: ${event.email}');

    final result = await authRepository.register(
      event.email,
      event.password,
      event.name,
    );

    result.fold(
      (failure) {
        AppLogger.e('Registration failed: ${failure.message}');
        emit(AuthError(failure.message));
      },
      (user) {
        AppLogger.i('Registration successful for: ${user.email}');
        emit(AuthAuthenticated(user));
      },
    );
  }

  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    AppLogger.i('Logout requested');

    final result = await authRepository.logout();

    result.fold(
      (failure) {
        AppLogger.e('Logout failed: ${failure.message}');
        emit(AuthError(failure.message));
      },
      (_) {
        AppLogger.i('Logout successful');
        emit(const AuthUnauthenticated());
      },
    );
  }

  Future<void> _onCheckAuthStatus(
    CheckAuthStatus event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    AppLogger.i('Checking auth status...');

    final result = await authRepository.getCurrentUser();

    result.fold(
      (failure) {
        AppLogger.w('No authenticated user');
        emit(const AuthUnauthenticated());
      },
      (user) {
        if (user != null) {
          AppLogger.i('User authenticated: ${user.email}');
          emit(AuthAuthenticated(user));
        } else {
          AppLogger.w('No user found');
          emit(const AuthUnauthenticated());
        }
      },
    );
  }

  Future<void> _onResetPasswordRequested(
    ResetPasswordRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    AppLogger.i('Password reset requested for: ${event.email}');

    final result = await authRepository.resetPassword(event.email);

    result.fold(
      (failure) {
        AppLogger.e('Password reset failed: ${failure.message}');
        emit(AuthError(failure.message));
      },
      (_) {
        AppLogger.i('Password reset email sent to: ${event.email}');
        emit(PasswordResetSent(event.email));
      },
    );
  }

  Future<void> _onUpdateProfileRequested(
    UpdateProfileRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    AppLogger.i('Profile update requested');

    final result = await authRepository.updateProfile(
      name: event.name,
      photoUrl: event.photoUrl,
    );

    result.fold(
      (failure) {
        AppLogger.e('Profile update failed: ${failure.message}');
        emit(AuthError(failure.message));
      },
      (user) {
        AppLogger.i('Profile updated successfully');
        emit(AuthAuthenticated(user));
      },
    );
  }
}
