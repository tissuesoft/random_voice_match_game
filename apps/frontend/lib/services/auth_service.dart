import 'package:shared_preferences/shared_preferences.dart';
import '../config/env.dart';
import '../models/game.dart';
import '../models/user.dart';
import 'api_client.dart';

class AuthService {
  AuthService(this._api);

  final ApiClient _api;
  static const _tokenKey = 'gamelink_jwt';

  Future<void> persistToken(String token) async {
    _api.setToken(token);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  Future<String?> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    if (token != null) _api.setToken(token);
    return token;
  }

  Future<void> clearToken() async {
    _api.setToken(null);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  Future<AuthResponse> register({
    required String email,
    required String password,
    required String nickname,
  }) async {
    final data = await _api.post(Env.apiBaseUrl, '/auth/register', body: {
      'email': email,
      'password': password,
      'nickname': nickname,
    });
    final res = AuthResponse.fromJson(data as Map<String, dynamic>);
    await persistToken(res.accessToken);
    return res;
  }

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final data = await _api.post(Env.apiBaseUrl, '/auth/login', body: {
      'email': email,
      'password': password,
    });
    final res = AuthResponse.fromJson(data as Map<String, dynamic>);
    await persistToken(res.accessToken);
    return res;
  }

  Future<AuthResponse> googleDevLogin({
    String? email,
    String? nickname,
  }) async {
    final data = await _api.post(Env.apiBaseUrl, '/auth/google/dev-login', body: {
      if (email != null) 'email': email,
      if (nickname != null) 'nickname': nickname,
    });
    if (data is Map && data['error'] != null) {
      throw ApiException(data['error'].toString());
    }
    final res = AuthResponse.fromJson(data as Map<String, dynamic>);
    await persistToken(res.accessToken);
    return res;
  }

  Future<User> me() async {
    final data = await _api.get(Env.apiBaseUrl, '/auth/me');
    return User.fromJson(data as Map<String, dynamic>);
  }

  Future<User> updateProfile(Map<String, dynamic> body) async {
    final data = await _api.put(Env.apiBaseUrl, '/profile', body: body);
    return User.fromJson(data as Map<String, dynamic>);
  }

  Future<List<Game>> fetchGames() async {
    final data = await _api.get(Env.apiBaseUrl, '/games');
    return (data as List)
        .map((e) => Game.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<PlayStyle>> fetchPlayStyles() async {
    final data = await _api.get(Env.apiBaseUrl, '/games/play-styles');
    return (data as List)
        .map((e) => PlayStyle.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<RecentMatch>> fetchRecent() async {
    final data = await _api.get(Env.apiBaseUrl, '/profile/recent');
    return (data as List)
        .map((e) => RecentMatch.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> addFriend(String addresseeId) async {
    await _api.post(Env.apiBaseUrl, '/social/friends', body: {
      'addresseeId': addresseeId,
    });
  }

  Future<void> report({
    required String reportedId,
    required String reason,
    String? matchRoomId,
    String? detail,
  }) async {
    await _api.post(Env.apiBaseUrl, '/social/reports', body: {
      'reportedId': reportedId,
      'reason': reason,
      if (matchRoomId != null) 'matchRoomId': matchRoomId,
      if (detail != null) 'detail': detail,
    });
  }

  Future<void> leaveRoom(String matchRoomId) async {
    await _api.post(Env.apiBaseUrl, '/matching/rooms/$matchRoomId/leave');
  }

  Future<Map<String, dynamic>> fetchVoiceToken(String matchRoomId) async {
    final data =
        await _api.get(Env.apiBaseUrl, '/voice/rooms/$matchRoomId/token');
    return data as Map<String, dynamic>;
  }
}
