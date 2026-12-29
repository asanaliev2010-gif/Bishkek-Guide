import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/error/auth_error_mapper.dart';
import '../repotisory/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository authRepository;
  StreamSubscription? _authStateSubscription;

  AuthBloc({required this.authRepository}) : super(AuthInitial()) {
    on<AuthCheckRequested>(_onAuthCheckRequested);
    on<AuthUserChanged>(_onAuthUserChanged);
    on<AuthSignInRequested>(_onSignInRequested);
    on<AuthSignUpRequested>(_onSignUpRequested);
    on<AuthForgotPasswordRequested>(_onForgotPasswordRequested);
    on<AuthSignOutRequested>(_onSignOutRequested);

    try {
      _authStateSubscription = authRepository.authStateChanges.listen(
        (user) => add(AuthUserChanged(user)),
        onError: (_) => add(const AuthUserChanged(null)),
      );
    } catch (_) {
      add(const AuthUserChanged(null));
    }
  }

  void _onAuthCheckRequested(
      AuthCheckRequested event, Emitter<AuthState> emit) {
    try {
      final user = authRepository.currentUser;
      if (user != null) {
        emit(Authenticated(user));
      } else {
        emit(Unauthenticated());
      }
    } catch (_) {
      emit(Unauthenticated());
    }
  }

  void _onAuthUserChanged(
      AuthUserChanged event, Emitter<AuthState> emit) {
    if (event.user != null) {
      emit(Authenticated(event.user!));
    } else {
      emit(Unauthenticated());
    }
  }

  Future<void> _onSignInRequested(
      AuthSignInRequested event, Emitter<AuthState> emit) async {
    final email = event.email.trim();
    final password = event.password.trim();

    if (email.isEmpty) {
      emit(const AuthError('Введите email'));
      return;
    }

    if (!_isValidEmail(email)) {
      emit(const AuthError('Введите корректный email'));
      return;
    }

    if (password.isEmpty) {
      emit(const AuthError('Введите пароль'));
      return;
    }

    emit(AuthLoading());

    try {
      final user = await authRepository.signInWithEmail(
        email: email,
        password: password,
      );
      emit(Authenticated(user));
    } catch (e) {
      final message = AuthErrorMapper.mapAuthException(e);
      emit(AuthError(message));
    }
  }

  Future<void> _onSignUpRequested(
      AuthSignUpRequested event, Emitter<AuthState> emit) async {
    final email = event.email.trim();
    final password = event.password;
    final confirmPassword = event.confirmPassword;
    final displayName = event.displayName?.trim();

    if (email.isEmpty) {
      emit(const AuthError('Введите email'));
      return;
    }

    if (!_isValidEmail(email)) {
      emit(const AuthError('Введите корректный email'));
      return;
    }

    if (password.isEmpty) {
      emit(const AuthError('Введите пароль'));
      return;
    }

    if (password.length < 6) {
      emit(const AuthError('Пароль должен содержать не менее 6 символов'));
      return;
    }

    if (password != confirmPassword) {
      emit(const AuthError('Пароли не совпадают'));
      return;
    }

    emit(AuthLoading());

    try {
      final user = await authRepository.signUpWithEmail(
        email: email,
        password: password,
        displayName: displayName,
      );
      emit(Authenticated(user));
    } catch (e) {
      final message = AuthErrorMapper.mapAuthException(e);
      emit(AuthError(message));
    }
  }

  Future<void> _onForgotPasswordRequested(
      AuthForgotPasswordRequested event, Emitter<AuthState> emit) async {
    final email = event.email.trim();

    if (email.isEmpty) {
      emit(const AuthError('Введите email для сброса пароля'));
      return;
    }

    if (!_isValidEmail(email)) {
      emit(const AuthError('Введите корректный email'));
      return;
    }

    emit(AuthLoading());

    try {
      await authRepository.sendPasswordResetEmail(email: email);
      emit(const PasswordResetEmailSent(
          'Инструкция по сбросу пароля отправлена на ваш email'));
    } catch (e) {
      final message = AuthErrorMapper.mapAuthException(e);
      emit(AuthError(message));
    }
  }

  Future<void> _onSignOutRequested(
      AuthSignOutRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      await authRepository.signOut();
      emit(Unauthenticated());
    } catch (e) {
      final message = AuthErrorMapper.mapAuthException(e);
      emit(AuthError(message));
    }
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  @override
  Future<void> close() {
    _authStateSubscription?.cancel();
    return super.close();
  }
}
