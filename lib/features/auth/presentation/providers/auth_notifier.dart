import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_provider.dart';
import 'auth_state.dart';

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthInitial();

  Future<void> signIn(String email, String password) async {
    state = const AuthLoading();
    final result = await ref.read(signInProvider)(email, password);
    state = result.fold<AuthState>(
      (failure) => AuthError(failure.message),
      (user) => Authenticated(user),
    );
  }

  Future<void> signUp(
    String name,
    String mobile,
    String email,
    String password,
  ) async {
    state = const AuthLoading();
    final result = await ref.read(signUpProvider)(
      name,
      mobile,
      email,
      password,
    );
    state = result.fold<AuthState>(
      (failure) => AuthError(failure.message),
      (_) => const RegistrationSuccess(),
    );
  }

  Future<void> signOut() async {
    state = const AuthLoading();
    final result = await ref.read(signOutProvider)();
    state = result.fold<AuthState>(
      (failure) => AuthError(failure.message),
      (_) => const Unauthenticated(),
    );
  }
}

final authNotifierProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
