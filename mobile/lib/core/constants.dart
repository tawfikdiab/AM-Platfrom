class AppConstants {
  // Change this to your deployed backend URL
  static const String baseUrl =
      String.fromEnvironment('BASE_URL', defaultValue: 'http://10.0.2.2:8000');

  static const String tokenKey = 'auth_token';

  static const List<String> assetTypes = ['stock', 'crypto', 'etf', 'bond'];

  static const Map<String, String> assetTypeLabels = {
    'stock': 'Stock',
    'crypto': 'Cryptocurrency',
    'etf': 'ETF',
    'bond': 'Bond',
  };

  static const Map<String, String> assetTypeIcons = {
    'stock': '📈',
    'crypto': '₿',
    'etf': '📊',
    'bond': '🏦',
  };
}
