import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/match_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_buttons.dart';
import 'voice_room_screen.dart';

class MatchingScreen extends StatefulWidget {
  const MatchingScreen({super.key});

  @override
  State<MatchingScreen> createState() => _MatchingScreenState();
}

class _MatchingScreenState extends State<MatchingScreen> {
  bool _navigated = false;

  @override
  Widget build(BuildContext context) {
    final match = context.watch<MatchProvider>();
    final status = match.status;

    if (status?.isMatched == true && !_navigated) {
      _navigated = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => VoiceRoomScreen(matchEvent: status!),
          ),
        );
      });
    }

    return Scaffold(
      body: Container(
        decoration: AppTheme.arcadePattern,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: () {
                      match.cancelMatching();
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.arrow_back),
                  ),
                ),
                const Spacer(),
                const MatchingPulse(size: 140),
                const SizedBox(height: 32),
                Text(
                  '매칭중...',
                  style: AppTheme.brandTitle(size: 28),
                ),
                const SizedBox(height: 12),
                Text(
                  '대기 ${match.waitingCount}명 · 예상 ${match.estimatedSeconds}s',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 16,
                  ),
                ),
                if (match.selectedGame != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    match.selectedGame!.displayName,
                    style: const TextStyle(
                      color: AppColors.lime,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                if (status != null && status.participants.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    '상대 발견! 입장 준비 중…',
                    style: const TextStyle(color: AppColors.success),
                  ),
                ],
                const Spacer(),
                OutlinedButton(
                  onPressed: () {
                    match.cancelMatching();
                    Navigator.pop(context);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                    side: const BorderSide(color: AppColors.surfaceElevated),
                    minimumSize: const Size(double.infinity, 48),
                  ),
                  child: const Text('매칭 취소'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
