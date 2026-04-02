import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/theme.dart';
import 'providers/auth_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/portfolio/portfolio_list_screen.dart';
import 'screens/portfolio/portfolio_detail_screen.dart';
import 'screens/transaction/add_transaction_screen.dart';
import 'screens/transaction/transaction_history_screen.dart';
import 'screens/profile_screen.dart';

void main() {
  runApp(const ProviderScope(child: App()));
}

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = GoRouter(
      redirect: (context, state) {
        final authState = ref.read(authProvider);
        if (authState.isLoading) return null;
        final isLoggedIn = authState.valueOrNull != null;
        final path = state.matchedLocation;
        final isAuthRoute = path == '/login' || path == '/register';
        if (!isLoggedIn && !isAuthRoute) return '/login';
        if (isLoggedIn && isAuthRoute) return '/';
        return null;
      },
      refreshListenable: _RouterRefreshStream(ref),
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

    return MaterialApp.router(
      title: 'AM Platform',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: router,
    );
  }
}

class _RouterRefreshStream extends ChangeNotifier {
  _RouterRefreshStream(WidgetRef ref) {
    ref.listenManual(authProvider, (_, __) => notifyListeners());
  }
}
