import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user.dart';
import 'services_provider.dart';

class AuthNotifier extends AsyncNotifier<User?> {
  @override
  Future<User?> build() async {
    final api = ref.read(apiServiceProvider);
    final hasToken = await api.hasToken();
    if (!hasToken) return null;
    try {
      return await ref.read(authServiceProvider).getMe();
    } catch (_) {
      await api.clearToken();
      return null;
    }
  }

  Future<void> login(String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final auth = await ref.read(authServiceProvider).login(
            email: email,
            password: password,
          );
      return auth.user;
    });
  }

  Future<void> register(String email, String name, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final auth = await ref.read(authServiceProvider).register(
            email: email,
            name: name,
            password: password,
          );
      return auth.user;
    });
  }

  Future<void> logout() async {
    await ref.read(authServiceProvider).logout();
    state = const AsyncData(null);
  }
}

final authProvider = AsyncNotifierProvider<AuthNotifier, User?>(() => AuthNotifier());
