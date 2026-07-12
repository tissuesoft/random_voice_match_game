import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/game.dart';
import '../providers/auth_provider.dart';
import '../providers/match_provider.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_buttons.dart';
import '../widgets/game_card.dart';
import '../widgets/play_style_sheet.dart';
import 'matching_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Game> _games = [];
  List<PlayStyle> _playStyles = [];
  List<RecentMatch> _recent = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
    context.read<MatchProvider>().listen();
  }

  Future<void> _load() async {
    final auth = context.read<AuthService>();
    try {
      final results = await Future.wait([
        auth.fetchGames(),
        auth.fetchPlayStyles(),
        auth.fetchRecent(),
      ]);
      if (!mounted) return;
      setState(() {
        _games = results[0] as List<Game>;
        _playStyles = results[1] as List<PlayStyle>;
        _recent = results[2] as List<RecentMatch>;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('데이터 로드 실패: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final match = context.watch<MatchProvider>();
    final auth = context.watch<AuthProvider>();
    final favorites = auth.user?.favoriteGameIds ?? [];

    return Scaffold(
      body: Container(
        decoration: AppTheme.heroGradient,
        child: SafeArea(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(child: _hero(auth)),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                      sliver: SliverToBoxAdapter(
                        child: Row(
                          children: [
                            const Text(
                              '게임 선택',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),
                            const Spacer(),
                            if (match.selectedGame != null)
                              Text(
                                match.selectedGame!.displayName,
                                style: const TextStyle(
                                  color: AppColors.lime,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 0.95,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (_, i) {
                            final game = _games[i];
                            return GameCard(
                              game: game,
                              selected: match.selectedGame?.id == game.id,
                              isFavorite: favorites.contains(game.id),
                              onTap: () => match.selectGame(game),
                            );
                          },
                          childCount: _games.length,
                        ),
                      ),
                    ),
                    if (_recent.isNotEmpty)
                      SliverToBoxAdapter(child: _recentSection()),
                    const SliverToBoxAdapter(child: SizedBox(height: 100)),
                  ],
                ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: PulsingStartButton(
          enabled: match.selectedGame != null,
          onPressed: match.selectedGame == null ? null : () => _onStart(match),
        ),
      ),
    );
  }

  Widget _hero(AuthProvider auth) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Game', style: AppTheme.brandTitle(size: 36)),
                  Text('Link', style: AppTheme.brandAccent(size: 36)),
                ],
              ),
              const Spacer(),
              IconButton(
                onPressed: () async {
                  await auth.logout();
                },
                icon: const Icon(Icons.logout, color: AppColors.textSecondary),
                tooltip: '로그아웃',
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '안녕하세요, ${auth.user?.nickname ?? 'Player'}',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _recentSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '최근 매칭',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _recent.length.clamp(0, 8),
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final r = _recent[i];
                final game = _games.where((g) => g.id == r.gameId).firstOrNull;
                return Chip(
                  label: Text(
                    game?.displayName ?? '게임',
                    style: const TextStyle(fontSize: 12),
                  ),
                  backgroundColor: AppColors.surface,
                  side: const BorderSide(color: AppColors.surfaceElevated),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _onStart(MatchProvider match) {
    final game = match.selectedGame;
    if (game == null) return;
    PlayStyleSheet.show(
      context,
      playStyles: _playStyles,
      game: game,
      onStart: (styles) {
        match.setPlayStyles(styles);
        match.startMatching();
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const MatchingScreen()),
        );
      },
    );
  }
}
