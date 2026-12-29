import 'dart:math' as math;
import 'package:flutter/material.dart';

class AtomLogo extends StatefulWidget {
  const AtomLogo({
    super.key,
    this.size = 96,
    this.animate = true,
    this.primaryColor,
    this.secondaryColor,
  });

  final double size;
  final bool animate;
  final Color? primaryColor;
  final Color? secondaryColor;

  @override
  State<AtomLogo> createState() => _AtomLogoState();
}

class _AtomLogoState extends State<AtomLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    );
    if (widget.animate) _controller.repeat();
  }

  @override
  void didUpdateWidget(covariant AtomLogo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.animate && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final primary = widget.primaryColor ?? scheme.primary;
    final secondary = widget.secondaryColor ?? scheme.secondary;

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, __) {
          return CustomPaint(
            painter: _AtomPainter(
              progress: _controller.value,
              primary: primary,
              secondary: secondary,
            ),
          );
        },
      ),
    );
  }
}

class _AtomPainter extends CustomPainter {
  _AtomPainter({
    required this.progress,
    required this.primary,
    required this.secondary,
  });

  final double progress;
  final Color primary;
  final Color secondary;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final rx = size.width * 0.44;
    final ry = size.height * 0.17;

    // Soft ambient nucleus glow
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          primary.withValues(alpha: 0.45),
          primary.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: size.width * 0.48));
    canvas.drawCircle(center, size.width * 0.48, glowPaint);

    final orbitPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.032
      ..color = primary.withValues(alpha: 0.85);

    const angles = [0.0, math.pi / 3, -math.pi / 3];
    for (int i = 0; i < angles.length; i++) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angles[i] + progress * math.pi * 0.25);

      final rect = Rect.fromCenter(
        center: Offset.zero,
        width: rx * 2,
        height: ry * 2,
      );
      canvas.drawOval(rect, orbitPaint);

      final theta = progress * 2 * math.pi + i * 2.1;
      final ex = rx * math.cos(theta);
      final ey = ry * math.sin(theta);

      canvas.drawCircle(
        Offset(ex, ey),
        size.width * 0.068,
        Paint()..color = i.isEven ? secondary : primary,
      );
      canvas.drawCircle(
        Offset(ex, ey),
        size.width * 0.03,
        Paint()..color = Colors.white,
      );
      canvas.restore();
    }

    // Nucleus
    final corePaint = Paint()
      ..shader = RadialGradient(
        colors: [Colors.white, primary, secondary],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: size.width * 0.14));
    canvas.drawCircle(center, size.width * 0.135, corePaint);
  }

  @override
  bool shouldRepaint(covariant _AtomPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.primary != primary ||
      oldDelegate.secondary != secondary;
}
