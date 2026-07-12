import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/chat_provider.dart';
import 'providers/match_provider.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';
import 'screens/profile_setup_screen.dart';
import 'services/api_client.dart';
import 'services/auth_service.dart';
import 'services/matching_service.dart';
import 'services/socket_service.dart';
import 'theme/app_theme.dart';

class GameLinkApp extends StatefulWidget {
  const GameLinkApp({super.key, this.initialOAuthToken});

  final String? initialOAuthToken;

  @override
  State<GameLinkApp> createState() => _GameLinkAppState();
}

class _GameLinkAppState extends State<GameLinkApp> {
  late final ApiClient _apiClient;
  late final AuthService _authService;
  late final SocketService _socketService;
  late final MatchingService _matchingService;
  late final AuthProvider _authProvider;
  late final MatchProvider _matchProvider;
  late final ChatProvider _chatProvider;

  @override
  void initState() {
    super.initState();
    _apiClient = ApiClient();
    _authService = AuthService(_apiClient);
    _socketService = SocketService();
    _matchingService = MatchingService(_socketService);
    _authProvider = AuthProvider(
      authService: _authService,
      apiClient: _apiClient,
      socketService: _socketService,
      matchingService: _matchingService,
    );
    _matchProvider = MatchProvider(_matchingService);
    _chatProvider = ChatProvider(_socketService);
    _authProvider.bootstrap(oauthToken: widget.initialOAuthToken);
  }

  @override
  void dispose() {
    _socketService.disconnect();
    _apiClient.dispose();
    _authProvider.dispose();
    _matchProvider.dispose();
    _chatProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: _apiClient),
        Provider<AuthService>.value(value: _authService),
        Provider<SocketService>.value(value: _socketService),
        Provider<MatchingService>.value(value: _matchingService),
        ChangeNotifierProvider<AuthProvider>.value(value: _authProvider),
        ChangeNotifierProvider<MatchProvider>.value(value: _matchProvider),
        ChangeNotifierProvider<ChatProvider>.value(value: _chatProvider),
      ],
      child: MaterialApp(
        title: 'GameLink',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        home: const _RootRouter(),
      ),
    );
  }
}

class _RootRouter extends StatelessWidget {
  const _RootRouter();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (auth.loading) {
      return Scaffold(
        body: Container(
          decoration: AppTheme.heroGradient,
          child: const Center(
            child: CircularProgressIndicator(color: AppColors.lime),
          ),
        ),
      );
    }

    if (!auth.isAuthenticated) {
      return const AuthScreen();
    }

    if (auth.needsProfile) {
      return const ProfileSetupScreen();
    }

    return const HomeScreen();
  }
}
