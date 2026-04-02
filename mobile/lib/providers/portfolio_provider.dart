import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/portfolio.dart';
import '../models/transaction.dart';
import 'services_provider.dart';

final portfoliosProvider = FutureProvider<List<Portfolio>>((ref) {
  return ref.read(portfolioServiceProvider).getPortfolios();
});

final holdingsProvider = FutureProvider.family<List<Holding>, int>((ref, portfolioId) {
  return ref.read(portfolioServiceProvider).getHoldings(portfolioId);
});

final performanceProvider = FutureProvider.family<PerformanceData, int>((ref, portfolioId) {
  return ref.read(portfolioServiceProvider).getPerformance(portfolioId);
});

final transactionsProvider = FutureProvider.family<List<Transaction>, int>((ref, portfolioId) {
  return ref.read(portfolioServiceProvider).getTransactions(portfolioId);
});
