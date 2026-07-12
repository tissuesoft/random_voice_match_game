import 'package:flutter/material.dart';
import '../models/game.dart';
import '../theme/app_theme.dart';
import 'play_style_chips.dart';

class PlayStyleSheet extends StatefulWidget {
  const PlayStyleSheet({
    super.key,
    required this.playStyles,
    required this.game,
    required this.onStart,
  });

  final List<PlayStyle> playStyles;
  final Game game;
  final void Function(List<String> selected) onStart;

  static Future<void> show(
    BuildContext context, {
    required List<PlayStyle> playStyles,
    required Game game,
    required void Function(List<String> selected) onStart,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PlayStyleSheet(
        playStyles: playStyles,
        game: game,
        onStart: onStart,
      ),
    );
  }

  @override
  State<PlayStyleSheet> createState() => _PlayStyleSheetState();
}

class _PlayStyleSheetState extends State<PlayStyleSheet> {
  final Set<String> _selected = {};

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Container(
      margin: const EdgeInsets.only(top: 48),
      decoration: const BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(
          top: BorderSide(color: AppColors.teal, width: 1),
        ),
      ),
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.textSecondary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            '플레이 스타일',
            style: AppTheme.brandTitle(size: 24),
          ),
          const SizedBox(height: 4),
          Text(
            '${widget.game.displayName} — 원하는 태그를 선택하세요',
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 20),
          PlayStyleChips(
            playStyles: widget.playStyles,
            selected: _selected,
            onToggle: (tag) {
              setState(() {
                if (_selected.contains(tag)) {
                  _selected.remove(tag);
                } else {
                  _selected.add(tag);
                }
              });
            },
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                widget.onStart(_selected.toList());
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.lime,
                foregroundColor: AppColors.charcoal,
              ),
              child: const Text(
                '매칭 시작',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
