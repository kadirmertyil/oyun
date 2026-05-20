// ============================================================================
// NEXORA - Cosmic Background (animated stars + nebula)
// ============================================================================
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme.dart';

class CosmicBackground extends StatefulWidget {
  const CosmicBackground({super.key, required this.child});

  final Widget child;

  @override
  State<CosmicBackground> createState() => _CosmicBackgroundState();
}

class _CosmicBackgroundState extends State<CosmicBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final List<_Star> _stars;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
    final math.Random rng = math.Random(42);
    _stars = List<_Star>.generate(60, (int i) {
      return _Star(
        dx: rng.nextDouble(),
        dy: rng.nextDouble(),
        radius: 0.5 + rng.nextDouble() * 1.6,
        phase: rng.nextDouble(),
        speed: 0.4 + rng.nextDouble() * 1.2,
      );
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: NexoraColors.bgGradient),
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _ctrl,
              builder: (BuildContext context, Widget? _) {
                return CustomPaint(
                  painter: _StarFieldPainter(t: _ctrl.value, stars: _stars),
                );
              },
            ),
          ),
          // Nebula highlights
          Positioned(
            left: -80,
            top: -80,
            child: _nebulaBlob(220, NexoraColors.accent.withOpacity(0.18)),
          ),
          Positioned(
            right: -60,
            bottom: -60,
            child: _nebulaBlob(260, NexoraColors.accentAlt.withOpacity(0.16)),
          ),
          Positioned.fill(child: widget.child),
        ],
      ),
    );
  }

  Widget _nebulaBlob(double size, Color color) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: <Color>[color, color.withOpacity(0.0)],
          ),
        ),
      ),
    );
  }
}

class _Star {
  _Star({
    required this.dx,
    required this.dy,
    required this.radius,
    required this.phase,
    required this.speed,
  });
  final double dx;
  final double dy;
  final double radius;
  final double phase;
  final double speed;
}

class _StarFieldPainter extends CustomPainter {
  _StarFieldPainter({required this.t, required this.stars});

  final double t;
  final List<_Star> stars;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint p = Paint()..style = PaintingStyle.fill;
    for (final _Star s in stars) {
      final double twinkle =
          0.4 + 0.6 * (0.5 + 0.5 * math.sin((t + s.phase) * s.speed * math.pi * 2));
      p.color = Colors.white.withOpacity(0.18 + 0.7 * twinkle * 0.4);
      canvas.drawCircle(
        Offset(s.dx * size.width, s.dy * size.height),
        s.radius,
        p,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StarFieldPainter old) => old.t != t;
}
