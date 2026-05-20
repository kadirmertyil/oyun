import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Hafif basma animasyonlu, gradient destekli buton.
class AnimatedButton extends StatefulWidget {
  const AnimatedButton({
    super.key,
    required this.child,
    required this.onTap,
    this.gradient,
    this.color,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
    this.borderRadius = 18,
    this.enabled = true,
    this.height,
    this.width,
    this.shadow = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final Gradient? gradient;
  final Color? color;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final bool enabled;
  final double? height;
  final double? width;
  final bool shadow;

  @override
  State<AnimatedButton> createState() => _AnimatedButtonState();
}

class _AnimatedButtonState extends State<AnimatedButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final disabled = !widget.enabled || widget.onTap == null;
    final defaultGrad = const LinearGradient(
      begin: Alignment.topLeft, end: Alignment.bottomRight,
      colors: [AppColors.accent, AppColors.accent2],
    );
    return GestureDetector(
      onTapDown: disabled ? null : (_) => setState(() => _down = true),
      onTapUp: disabled ? null : (_) => setState(() => _down = false),
      onTapCancel: disabled ? null : () => setState(() => _down = false),
      onTap: disabled ? null : widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 90),
        curve: Curves.easeOut,
        child: AnimatedOpacity(
          opacity: disabled ? 0.45 : 1.0,
          duration: const Duration(milliseconds: 140),
          child: Container(
            width: widget.width,
            height: widget.height,
            padding: widget.padding,
            decoration: BoxDecoration(
              gradient: widget.color != null ? null : (widget.gradient ?? defaultGrad),
              color: widget.color,
              borderRadius: BorderRadius.circular(widget.borderRadius),
              boxShadow: widget.shadow ? [
                BoxShadow(
                  color: AppColors.accent.withOpacity(0.30),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ] : null,
            ),
            child: Center(child: widget.child),
          ),
        ),
      ),
    );
  }
}
