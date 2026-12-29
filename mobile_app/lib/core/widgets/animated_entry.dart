import 'package:flutter/material.dart';

class AnimatedEntry extends StatelessWidget {
  const AnimatedEntry({
    super.key,
    required this.child,
    this.delayMs = 0,
    this.enabled = true,
  });

  final Widget child;
  final int delayMs;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 360 + delayMs.clamp(0, 320)),
      curve: Curves.easeOutCubic,
      builder: (_, value, c) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, (1 - value) * 16),
          child: c,
        ),
      ),
      child: child,
    );
  }
}
