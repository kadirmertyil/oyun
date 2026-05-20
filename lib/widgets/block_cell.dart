import 'package:flutter/material.dart';

/// Tek bir hücre gösterimi: dolu / boş / preview.
class BlockCell extends StatelessWidget {
  const BlockCell({
    super.key,
    required this.color,
    this.isPreview = false,
    this.isInvalid = false,
    this.glow = false,
    this.scale = 1.0,
  });

  final Color? color;
  final bool isPreview;
  final bool isInvalid;
  final bool glow;
  final double scale;

  @override
  Widget build(BuildContext context) {
    if (color == null && !isPreview) {
      return Container(
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.04),
          borderRadius: BorderRadius.circular(6),
        ),
      );
    }
    final c = isPreview
        ? (isInvalid ? Colors.red.withOpacity(0.5) : (color ?? Colors.white).withOpacity(0.5))
        : color!;
    return AnimatedScale(
      duration: const Duration(milliseconds: 160),
      scale: scale,
      child: Container(
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [c.withOpacity(isPreview ? 0.55 : 1.0), c.withOpacity(isPreview ? 0.35 : 0.7)],
          ),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: Colors.white.withOpacity(0.18), width: 1),
          boxShadow: glow
              ? [BoxShadow(color: c.withOpacity(0.7), blurRadius: 14, spreadRadius: 1)]
              : [BoxShadow(color: Colors.black.withOpacity(0.25), blurRadius: 4, offset: const Offset(0, 2))],
        ),
        child: Stack(
          children: [
            // Üst-sol parlaklık
            Positioned(
              top: 1, left: 1,
              child: Container(
                width: 6, height: 6,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.45),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
