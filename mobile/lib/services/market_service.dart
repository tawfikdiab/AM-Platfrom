import 'api_service.dart';

class MarketService {
  final ApiService _api;
  MarketService(this._api);

  Future<Map<String, dynamic>> getPrice(String symbol, String assetType) async {
    final resp = await _api.get('/market/price/$symbol', params: {'asset_type': assetType});
    return Map<String, dynamic>.from(resp.data);
  }

  Future<List<Map<String, dynamic>>> searchSymbols(String query) async {
    final resp = await _api.get('/market/search', params: {'q': query});
    return (resp.data as List).cast<Map<String, dynamic>>();
  }
}
