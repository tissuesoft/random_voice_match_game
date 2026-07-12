import 'package:flutter/material.dart';
import '../models/game.dart';
import '../theme/app_theme.dart';

class GameCard extends StatelessWidget {
  const GameCard({
    super.key,
    required this.game,
    required this.selected,
    required this.onTap,
    this.isFavorite = false,
  });

  final Game game;
  final bool selected;
  final bool isFavorite;
  final VoidCallback onTap;

  static IconData _iconFor(String? key) {
    switch (key) {
      case 'lol':
        return Icons.shield;
      case 'valorant':
        return Icons.gps_fixed;
      case 'pubg':
      case 'pubgm':
        return Icons.landscape;
      case 'lostark':
        return Icons.auto_awesome;
      case 'maple':
        return Icons.park;
      case 'brawl':
        return Icons.sports_martial_arts;
      case 'fc':
        return Icons.sports_soccer;
      case 'genshin':
        return Icons.star;
      default:
        return Icons.sports_esports;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: selected
              ? const LinearGradient(
                  colors: [AppColors.teal, Color(0xFF0A5C5F)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : LinearGradient(
                  colors: [
                    AppColors.surface,
                    AppColors.surfaceElevated.withOpacity( 0.8),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
          border: Border.all(
            color: selected ? AppColors.lime : AppColors.surfaceElevated,
            width: selected ? 2 : 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppColors.lime.withOpacity( 0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    _iconFor(game.iconKey),
                    color: selected ? AppColors.lime : AppColors.tealLight,
                    size: 28,
                  ),
                  const Spacer(),
                  Text(
                    game.displayName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: selected
                          ? AppColors.textPrimary
                          : AppColors.textPrimary.withOpacity( 0.9),
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),
            if (isFavorite)
              const Positioned(
                top: 8,
                right: 8,
                child: Icon(Icons.favorite, size: 14, color: AppColors.lime),
              ),
          ],
        ),
      ),
    );
  }
}
