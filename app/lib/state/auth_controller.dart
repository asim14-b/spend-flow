import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/api/token_store.dart';
import '../data/models/user.dart';
import '../data/repositories/auth_repository.dart';
import 'providers.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState {
  final AuthStatus status;
  final AppUser? user;

  const AuthState({required this.status, this.user});

  const AuthState.unknown() : status = AuthStatus.unknown, user = null;

  AuthState copyWith({AuthStatus? status, AppUser? user}) =>
      AuthState(status: status ?? this.status, user: user ?? this.user);
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);

class AuthController extends Notifier<AuthState> {
  late final AuthRepository _auth = ref.read(authRepositoryProvider);
  late final TokenStore _tokens = ref.read(tokenStoreProvider);

  @override
  AuthState build() => const AuthState.unknown();

  /// Called once at startup (splash). Restores a session if a refresh token is
  /// stored and still resolves to a valid user.
  Future<void> bootstrap() async {
    if (!await _tokens.hasSession()) {
      state = const AuthState(status: AuthStatus.unauthenticated);
      return;
    }
    try {
      final user = await _auth.me();
      state = AuthState(status: AuthStatus.authenticated, user: user);
    } catch (_) {
      await _tokens.clear();
      state = const AuthState(status: AuthStatus.unauthenticated);
    }
  }

  /// Throws [ApiException] on failure for the screen to surface.
  Future<void> login({required String email, required String pin}) async {
    final pair = await _auth.login(email: email, pin: pin);
    await _tokens.save(pair);
    final user = await _auth.me();
    state = AuthState(status: AuthStatus.authenticated, user: user);
  }

  Future<void> logout() async {
    await _tokens.clear();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  /// Invoked by the API client when a refresh fails — session is unrecoverable.
  void forceLogout() {
    _tokens.clear();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  void setUser(AppUser user) {
    state = state.copyWith(user: user);
  }
}
