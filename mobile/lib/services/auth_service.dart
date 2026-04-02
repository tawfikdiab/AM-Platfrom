import '../models/user.dart';
import 'api_service.dart';

class AuthService {
  final ApiService _api;
  AuthService(this._api);

  Future<AuthResponse> register({
    required String email,
    required String name,
    required String password,
  }) async {
    final resp = await _api.post('/auth/register', data: {
      'email': email,
      'name': name,
      'password': password,
    });
    final auth = AuthResponse.fromJson(resp.data);
    await _api.saveToken(auth.accessToken);
    return auth;
  }

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final resp = await _api.post('/auth/login', data: {
      'email': email,
      'password': password,
    });
    final auth = AuthResponse.fromJson(resp.data);
    await _api.saveToken(auth.accessToken);
    return auth;
  }

  Future<User> getMe() async {
    final resp = await _api.get('/auth/me');
    return User.fromJson(resp.data);
  }

  Future<void> logout() => _api.clearToken();
}
