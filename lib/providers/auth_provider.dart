import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'service_providers.dart';

/// Immutable user authentication / onboarding state.
class AuthState {
  final bool isLoggedIn;
  final String userName;
  final String userEmail;

  const AuthState({
    required this.isLoggedIn,
    required this.userName,
    required this.userEmail,
  });
}

/// Manages login/logout state and persists it with [StorageService].
class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    final storage = ref.read(storageServiceProvider);
    return AuthState(
      isLoggedIn: storage.isLoggedIn,
      userName: storage.userName,
      userEmail: storage.userEmail,
    );
  }

  Future<void> login({required String name, required String email}) async {
    final storage = ref.read(storageServiceProvider);
    await storage.saveUserSession(name: name.trim(), email: email.trim());
    state = AuthState(
      isLoggedIn: true,
      userName: name.trim(),
      userEmail: email.trim(),
    );
  }

  Future<void> logout() async {
    final storage = ref.read(storageServiceProvider);
    await storage.clearUserSession();
    state = const AuthState(
      isLoggedIn: false,
      userName: '',
      userEmail: '',
    );
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
