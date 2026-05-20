// ============================================================================
// NEXORA - Animated Logo (CustomPainter, no asset dependencies)
// ============================================================================
//
// A hex-star inscribed in a glowing circle, with the wordmark "NEXORA" below.
// Pulses gently. No external assets required.
// ----------------------------------------------------------------------------
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme.dart';

class NexoraLogo extends StatefulWidget {
  const NexoraLogo({
    super.key,
    this.size = 140,
    this.showWordmark = true,
    this.tagline,
  });

  final double size;
  final bool showWordmark;
  final String? tagline;

  @override
  State<NexoraLogo> createState() => _NexoraLogoState();
}

class _NexoraLogoState extends State<NexoraLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        AnimatedBuilder(
          animation: _ctrl,
          builder: (BuildContext context, Widget? _) {
            return SizedBox(
              width: widget.size,
              height: widget.size,
              child: CustomPaint(
                painter: _NexoraMarkPainter(t: _ctrl.value),
              ),
            );
          },
        ),
        if (widget.showWordmark) ...<Widget>[
          const SizedBox(height: 14),
          ShaderMask(
            shaderCallback: (Rect bounds) {
              return const LinearGradient(
                colors: <Color>[
                  NexoraColors.accent,
                  Colors.white,
                  NexoraColors.accentAlt,
                ],
              ).createShader(bounds);
            },
            child: const Text(
              'NEXORA',
              style: TextStyle(
                color: Colors.white,
                fontSize: 36,
                fontWeight: FontWeight.w900,
                letterSpacing: 12,
                shadows: <Shadow>[
                  Shadow(
                    blurRadius: 24,
                    color: NexoraColors.accent,
                  ),
                ],
              ),
            ),
          ),
          if (widget.tagline != null) ...<Widget>[
            const SizedBox(height: 6),
            Text(
              widget.tagline!,
              style: const TextStyle(
                color: NexoraColors.textSecondary,
                fontSize: 12,
                letterSpacing: 5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ],
    );
  }
}

class _NexoraMarkPainter extends CustomPainter {
  _NexoraMarkPainter({required this.t});

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = size.width * 0.42;
    final double pulse = 0.85 + 0.15 * math.sin(t * 2 * math.pi);

    // Outer glow ring
    final Paint glow = Paint()
      ..shader = RadialGradient(
        colors: <Color>[
          NexoraColors.accent.withOpacity(0.55 * pulse),
          NexoraColors.accentAlt.withOpacity(0.0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 1.6));
    canvas.drawCircle(center, radius * 1.6, glow);

    // Outer ring (rotating gradient effect via stroke)
    final Paint ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: 2 * math.pi,
        transform: GradientRotation(t * 2 * math.pi),
        colors: const <Color>[
          NexoraColors.accent,
          NexoraColors.accentAlt,
          NexoraColors.accent,
          NexoraColors.accentAlt,
          NexoraColors.accent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, ring);

    // Hex star (two overlapping triangles)
    final Path star = _buildHexStar(center, radius * 0.78);

    final Paint starFill = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[
          NexoraColors.accent,
          NexoraColors.accentAlt,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawPath(star, starFill);

    final Paint starStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = Colors.white.withOpacity(0.65);
    canvas.drawPath(star, starStroke);

    // Inner core (white pulse dot)
    final Paint core = Paint()
      ..color = Colors.white.withOpacity(0.9 * pulse);
    canvas.drawCircle(center, radius * 0.12 * pulse, core);
  }

  Path _buildHexStar(Offset c, double r) {
    final Path path = Path();
    // Triangle 1 (pointing up)
    for (int i = 0; i < 3; i++) {
      final double a = -math.pi / 2 + (i * 2 * math.pi / 3);
      final Offset p = Offset(c.dx + r * math.cos(a), c.dy + r * math.sin(a));
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    // Triangle 2 (pointing down)
    final Path p2 = Path();
    for (int i = 0; i < 3; i++) {
      final double a = math.pi / 2 + (i * 2 * math.pi / 3);
      final Offset p = Offset(c.dx + r * math.cos(a), c.dy + r * math.sin(a));
      if (i == 0) {
        p2.moveTo(p.dx, p.dy);
      } else {
        p2.lineTo(p.dx, p.dy);
      }
    }
    p2.close();
    path.addPath(p2, Offset.zero);
    return path;
  }

  @override
  bool shouldRepaint(covariant _NexoraMarkPainter oldDelegate) =>
      oldDelegate.t != t;
}
