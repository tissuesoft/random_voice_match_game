import 'package:flutter/material.dart';
import '../models/game.dart';
import '../theme/app_theme.dart';

class PlayStyleChips extends StatelessWidget {
  const PlayStyleChips({
    super.key,
    required this.playStyles,
    required this.selected,
    required this.onToggle,
  });

  final List<PlayStyle> playStyles;
  final Set<String> selected;
  final void Function(String tag) onToggle;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: playStyles.map((ps) {
        final isOn = selected.contains(ps.tag);
        return FilterChip(
          label: Text(ps.labelKo),
          selected: isOn,
          onSelected: (_) => onToggle(ps.tag),
          showCheckmark: false,
          backgroundColor: AppColors.surface,
          selectedColor: AppColors.teal,
          labelStyle: TextStyle(
            color: isOn ? AppColors.lime : AppColors.textSecondary,
            fontWeight: isOn ? FontWeight.w700 : FontWeight.w500,
            fontSize: 13,
          ),
          side: BorderSide(
            color: isOn ? AppColors.lime : AppColors.surfaceElevated,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        );
      }).toList(),
    );
  }
}
