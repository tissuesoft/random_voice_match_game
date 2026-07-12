import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class PulsingStartButton extends StatefulWidget {
  const PulsingStartButton({
    super.key,
    required this.onPressed,
    this.enabled = true,
    this.label = 'START',
  });

  final VoidCallback? onPressed;
  final bool enabled;
  final String label;

  @override
  State<PulsingStartButton> createState() => _PulsingStartButtonState();
}

class _PulsingStartButtonState extends State<PulsingStartButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _scale = Tween<double>(begin: 1.0, end: 1.04).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.enabled && widget.onPressed != null;
    if (!enabled) _ctrl.stop();
    if (enabled && !_ctrl.isAnimating) _ctrl.repeat(reverse: true);

    return ScaleTransition(
      scale: enabled ? _scale : const AlwaysStoppedAnimation(1.0),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? widget.onPressed : null,
          borderRadius: BorderRadius.circular(20),
          child: Ink(
            height: 64,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                colors: enabled
                    ? [AppColors.lime, AppColors.limeDim]
                    : [AppColors.surfaceElevated, AppColors.surface],
              ),
              boxShadow: enabled
                  ? [
                      BoxShadow(
                        color: AppColors.lime.withOpacity( 0.45),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ]
                  : null,
            ),
            child: Center(
              child: Text(
                widget.label,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 3,
                  color: enabled ? AppColors.charcoal : AppColors.textSecondary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MatchingPulse extends StatefulWidget {
  const MatchingPulse({super.key, this.size = 120});

  final double size;

  @override
  State<MatchingPulse> createState() => _MatchingPulseState();
}

class _MatchingPulseState extends State<MatchingPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) {
        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              _ring(0.0, 0.35),
              _ring(0.33, 0.25),
              _ring(0.66, 0.15),
              Container(
                width: widget.size * 0.35,
                height: widget.size * 0.35,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.teal,
                ),
                child: const Icon(
                  Icons.headset_mic,
                  color: AppColors.lime,
                  size: 32,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _ring(double phase, double opacity) {
    final t = (_ctrl.value + phase) % 1.0;
    final scale = 0.5 + t * 0.8;
    return Transform.scale(
      scale: scale,
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.lime.withOpacity( opacity * (1 - t)),
            width: 2,
          ),
        ),
      ),
    );
  }
}
