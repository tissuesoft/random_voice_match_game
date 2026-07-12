import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/matching_service.dart';
import '../services/socket_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required AuthService authService,
    required ApiClient apiClient,
    required SocketService socketService,
    required MatchingService matchingService,
  })  : _auth = authService,
        _api = apiClient,
        _socket = socketService,
        _matching = matchingService;

  final AuthService _auth;
  final ApiClient _api;
  final SocketService _socket;
  final MatchingService _matching;

  User? _user;
  bool _loading = true;
  String? _error;

  User? get user => _user;
  bool get isAuthenticated => _user != null && _api.token != null;
  bool get needsProfile => _user != null && !_user!.profileCompleted;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> bootstrap({String? oauthToken}) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      if (oauthToken != null && oauthToken.isNotEmpty) {
        await _auth.persistToken(oauthToken);
      } else {
        await _auth.loadToken();
      }

      if (_api.token != null) {
        _user = await _auth.me();
        _connectSocket();
      }
    } catch (e) {
      await _auth.clearToken();
      _user = null;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void _connectSocket() {
    final token = _api.token;
    if (token == null) return;
    _socket.connect(token);
  }

  Future<bool> login(String email, String password) async {
    _error = null;
    notifyListeners();
    try {
      final res = await _auth.login(email: email, password: password);
      _user = res.user;
      _connectSocket();
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String email, String password, String nickname) async {
    _error = null;
    notifyListeners();
    try {
      final res = await _auth.register(
        email: email,
        password: password,
        nickname: nickname,
      );
      _user = res.user;
      _connectSocket();
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      notifyListeners();
      return false;
    }
  }

  Future<bool> googleDevLogin() async {
    _error = null;
    notifyListeners();
    try {
      final res = await _auth.googleDevLogin();
      _user = res.user;
      _connectSocket();
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      notifyListeners();
      return false;
    }
  }

  Future<bool> completeProfile({
    required String nickname,
    required int age,
    required String gender,
    required String country,
    required String language,
  }) async {
    _error = null;
    notifyListeners();
    try {
      _user = await _auth.updateProfile({
        'nickname': nickname,
        'age': age,
        'gender': gender,
        'country': country,
        'language': language,
      });
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      notifyListeners();
      return false;
    }
  }

  Future<void> refreshUser() async {
    if (_api.token == null) return;
    _user = await _auth.me();
    notifyListeners();
  }

  Future<void> logout() async {
    _matching.offStatus();
    _socket.disconnect();
    await _auth.clearToken();
    _user = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
