import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/portfolio_service.dart';
import '../services/market_service.dart';

final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(ref.read(apiServiceProvider));
});

final portfolioServiceProvider = Provider<PortfolioService>((ref) {
  return PortfolioService(ref.read(apiServiceProvider));
});

final marketServiceProvider = Provider<MarketService>((ref) {
  return MarketService(ref.read(apiServiceProvider));
});
