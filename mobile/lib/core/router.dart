import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/portfolio/portfolio_list_screen.dart';
import '../screens/portfolio/portfolio_detail_screen.dart';
import '../screens/transaction/add_transaction_screen.dart';
import '../screens/transaction/transaction_history_screen.dart';
import '../screens/profile_screen.dart';

GoRouter buildRouter(WidgetRef ref) {
  return GoRouter(
    redirect: (context, state) {
      final authState = ref.read(authProvider);
      final isLoggedIn = authState.valueOrNull != null;
      final isAuthRoute =
          state.matchedLocation == '/login' || state.matchedLocation == '/register';

      if (!isLoggedIn && !isAuthRoute) return '/login';
      if (isLoggedIn && isAuthRoute) return '/';
      return null;
    },
    refreshListenable: _AuthListenable(ref),
    routes: [
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
      GoRoute(path: '/', builder: (_, __) => const DashboardScreen()),
      GoRoute(path: '/portfolios', builder: (_, __) => const PortfolioListScreen()),
      GoRoute(
        path: '/portfolios/:id',
        builder: (_, state) => PortfolioDetailScreen(
          portfolioId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/portfolios/:id/add-transaction',
        builder: (_, state) => AddTransactionScreen(
          portfolioId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/portfolios/:id/transactions',
        builder: (_, state) => TransactionHistoryScreen(
          portfolioId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
    ],
  );
}

class _AuthListenable extends _Listenable {
  final WidgetRef ref;
  _AuthListenable(this.ref);

  @override
  void addListener(void Function() listener) {
    ref.listenManual(authProvider, (_, __) => listener());
  }

  @override
  void removeListener(void Function() listener) {}
}

abstract class _Listenable {
  void addListener(void Function() listener);
  void removeListener(void Function() listener);
}
