import 'package:flutter/material.dart';

class ScienceCard extends StatefulWidget {
  const ScienceCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.gradient,
    this.borderRadius = 20,
    this.reduceMotion = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Gradient? gradient;
  final double borderRadius;
  final bool reduceMotion;

  @override
  State<ScienceCard> createState() => _ScienceCardState();
}

class _ScienceCardState extends State<ScienceCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final border = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : const Color(0xFF0F172A).withValues(alpha: 0.07);

    final content = AnimatedScale(
      scale: (_pressed && widget.onTap != null && !widget.reduceMotion)
          ? 0.97
          : 1.0,
      duration: const Duration(milliseconds: 110),
      child: Container(
        decoration: BoxDecoration(
          color: widget.gradient == null ? bg : null,
          gradient: widget.gradient,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          border: widget.gradient == null ? Border.all(color: border) : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.045),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          child: InkWell(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            onTap: widget.onTap,
            onHighlightChanged: (v) {
              if (mounted) setState(() => _pressed = v);
            },
            child: Padding(padding: widget.padding, child: widget.child),
          ),
        ),
      ),
    );

    return content;
  }
}
