import '../models/portfolio.dart';
import '../models/transaction.dart';
import 'api_service.dart';

class PortfolioService {
  final ApiService _api;
  PortfolioService(this._api);

  Future<List<Portfolio>> getPortfolios() async {
    final resp = await _api.get('/portfolios');
    return (resp.data as List).map((j) => Portfolio.fromJson(j)).toList();
  }

  Future<Portfolio> createPortfolio({
    required String name,
    String? description,
    String currency = 'USD',
  }) async {
    final resp = await _api.post('/portfolios', data: {
      'name': name,
      'description': description,
      'currency': currency,
    });
    return Portfolio.fromJson(resp.data);
  }

  Future<void> deletePortfolio(int id) => _api.delete('/portfolios/$id');

  Future<List<Holding>> getHoldings(int portfolioId) async {
    final resp = await _api.get('/portfolios/$portfolioId/holdings');
    return (resp.data as List).map((j) => Holding.fromJson(j)).toList();
  }

  Future<PerformanceData> getPerformance(int portfolioId) async {
    final resp = await _api.get('/portfolios/$portfolioId/performance');
    return PerformanceData.fromJson(resp.data);
  }

  Future<List<Transaction>> getTransactions(
    int portfolioId, {
    String? symbol,
    String? assetType,
    String? transactionType,
    int limit = 50,
    int offset = 0,
  }) async {
    final resp = await _api.get(
      '/portfolios/$portfolioId/transactions',
      params: {
        if (symbol != null) 'symbol': symbol,
        if (assetType != null) 'asset_type': assetType,
        if (transactionType != null) 'transaction_type': transactionType,
        'limit': limit,
        'offset': offset,
      },
    );
    return (resp.data as List).map((j) => Transaction.fromJson(j)).toList();
  }

  Future<Transaction> createTransaction(
    int portfolioId, {
    required String symbol,
    String? name,
    required String assetType,
    required String transactionType,
    required double quantity,
    required double price,
    String? notes,
  }) async {
    final resp = await _api.post(
      '/portfolios/$portfolioId/transactions',
      data: {
        'symbol': symbol.toUpperCase(),
        'name': name,
        'asset_type': assetType,
        'transaction_type': transactionType,
        'quantity': quantity,
        'price': price,
        'notes': notes,
      },
    );
    return Transaction.fromJson(resp.data);
  }
}
