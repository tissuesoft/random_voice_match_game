import 'package:flutter/material.dart';
import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // OAuth callback: ?token=... (web redirect from Google)
  final uri = Uri.base;
  final oauthToken = uri.queryParameters['token'];

  runApp(GameLinkApp(initialOAuthToken: oauthToken));
}
