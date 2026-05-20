// ============================================================================
// NEXORA - Gem Widget (single cell rendering)
// ============================================================================
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/game_state.dart';

class GemWidget extends StatefulWidget {
  const GemWidget({
    super.key,
    required this.kind,
    required this.size,
    required this.clearing,
    required this.armed,
  });

  /// -1 empty; 0..4 color; 100 NOVA
  final int kind;
  final double size;
  final bool clearing;

  /// True if supernova is armed (highlights tappable gems).
  final bool armed;

  @override
  State<GemWidget> createState() => _GemWidgetState();
}

class _GemWidgetState extends State<GemWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.kind == CellKind.empty) {
      return const SizedBox.shrink();
    }
    return AnimatedScale(
      duration: const Duration(milliseconds: 220),
      curve: widget.clearing ? Curves.easeOutBack : Curves.easeOutCubic,
      scale: widget.clearing ? 1.4 : 1.0,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 220),
        opacity: widget.clearing ? 0.0 : 1.0,
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (BuildContext context, Widget? _) {
            final double pulse =
                0.85 + 0.15 * math.sin(_ctrl.value * 2 * math.pi);
            return Padding(
              padding: EdgeInsets.all(widget.size * 0.08),
              child: CustomPaint(
                size: Size.square(widget.size),
                painter: _GemPainter(
                  kind: widget.kind,
                  pulse: pulse,
                  armed: widget.armed,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _GemPainter extends CustomPainter {
  _GemPainter({
    required this.kind,
    required this.pulse,
    required this.armed,
  });

  final int kind;
  final double pulse;
  final bool armed;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double r = size.width / 2;

    if (kind == CellKind.nova) {
      _paintNova(canvas, center, r);
      return;
    }
    _paintGem(canvas, center, r, kind);
  }

  void _paintGem(Canvas canvas, Offset center, double r, int colorIdx) {
    final Color base =
        NexoraColors.gemColors[colorIdx % NexoraColors.gemColors.length];

    // Outer glow
    final Paint glow = Paint()
      ..shader = RadialGradient(
        colors: <Color>[
          base.withOpacity(armed ? 0.85 : 0.45 * pulse),
          base.withOpacity(0.0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: r * 1.4));
    canvas.drawCircle(center, r * 1.3, glow);

    // Hexagonal gem body
    final Path hex = _hexagon(center, r * 0.92);
    final Paint body = Paint()
      ..shader = NexoraColors.gemGradient(colorIdx)
          .createShader(Rect.fromCircle(center: center, radius: r));
    canvas.drawPath(hex, body);

    // Inner facet
    final Paint facet = Paint()
      ..color = Colors.white.withOpacity(0.18)
      ..style = PaintingStyle.fill;
    final Path facetPath = _hexagon(
      Offset(center.dx, center.dy - r * 0.18),
      r * 0.42,
    );
    canvas.drawPath(facetPath, facet);

    // Highlight dot
    final Paint dot = Paint()..color = Colors.white.withOpacity(0.85);
    canvas.drawCircle(
      Offset(center.dx - r * 0.28, center.dy - r * 0.32),
      r * 0.10,
      dot,
    );

    // Outline
    final Paint outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = base.withOpacity(0.95);
    canvas.drawPath(hex, outline);
  }

  void _paintNova(Canvas canvas, Offset center, double r) {
    // Outer rotating rings
    final Paint glow = Paint()
      ..shader = RadialGradient(
        colors: <Color>[
          NexoraColors.novaGlow.withOpacity(0.9 * pulse),
          NexoraColors.novaGlow.withOpacity(0.0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: r * 1.6));
    canvas.drawCircle(center, r * 1.55, glow);

    // Star burst
    final Paint star = Paint()
      ..shader = const LinearGradient(
        colors: <Color>[
          NexoraColors.novaCore,
          NexoraColors.novaGlow,
          NexoraColors.accentAlt,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: r));
    final Path s = _starPath(center, r * 0.95, 6);
    canvas.drawPath(s, star);

    // Inner white core
    final Paint core = Paint()..color = Colors.white;
    canvas.drawCircle(center, r * 0.22 * pulse, core);
  }

  Path _hexagon(Offset c, double r) {
    final Path p = Path();
    for (int i = 0; i < 6; i++) {
      final double a = -math.pi / 2 + i * math.pi / 3;
      final double x = c.dx + r * math.cos(a);
      final double y = c.dy + r * math.sin(a);
      if (i == 0) {
        p.moveTo(x, y);
      } else {
        p.lineTo(x, y);
      }
    }
    p.close();
    return p;
  }

  Path _starPath(Offset c, double r, int points) {
    final Path p = Path();
    final double inner = r * 0.45;
    for (int i = 0; i < points * 2; i++) {
      final double rad = i.isEven ? r : inner;
      final double a = -math.pi / 2 + i * math.pi / points;
      final double x = c.dx + rad * math.cos(a);
      final double y = c.dy + rad * math.sin(a);
      if (i == 0) {
        p.moveTo(x, y);
      } else {
        p.lineTo(x, y);
      }
    }
    p.close();
    return p;
  }

  @override
  bool shouldRepaint(covariant _GemPainter old) =>
      old.kind != kind || old.pulse != pulse || old.armed != armed;
}
