import 'package:flutter/material.dart';

class AiOrbFab extends StatefulWidget {
  const AiOrbFab({
    super.key,
    required this.onTap,
    required this.tooltip,
    this.animate = true,
  });

  final VoidCallback onTap;
  final String tooltip;
  final bool animate;

  @override
  State<AiOrbFab> createState() => _AiOrbFabState();
}

class _AiOrbFabState extends State<AiOrbFab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    if (widget.animate) _pulse.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant AiOrbFab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && !_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    } else if (!widget.animate && _pulse.isAnimating) {
      _pulse.stop();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: widget.tooltip,
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (_, child) {
          final scale = widget.animate ? 1.0 + (_pulse.value * 0.06) : 1.0;
          return Transform.scale(
            scale: scale,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [scheme.primary, scheme.secondary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: scheme.primary
                        .withValues(alpha: 0.35 + (_pulse.value * 0.2)),
                    blurRadius: 18,
                    spreadRadius: widget.animate ? _pulse.value * 3 : 0,
                  ),
                ],
              ),
              child: child,
            ),
          );
        },
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: widget.onTap,
            child: const SizedBox(
              width: 58,
              height: 58,
              child: Icon(
                Icons.auto_awesome_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
