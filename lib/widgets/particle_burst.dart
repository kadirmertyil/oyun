import 'dart:math';
import 'package:flutter/material.dart';

/// Hafif partikül patlaması efekti (Lottie/Rive olmadan custom paint).
/// Çağrı: ParticleBurst(active: true, color: Colors.gold)
class ParticleBurst extends StatefulWidget {
  const ParticleBurst({
    super.key,
    required this.active,
    required this.color,
    this.size = 200,
    this.particleCount = 30,
    this.duration = const Duration(milliseconds: 800),
  });

  final bool active;
  final Color color;
  final double size;
  final int particleCount;
  final Duration duration;

  @override
  State<ParticleBurst> createState() => _ParticleBurstState();
}

class _ParticleBurstState extends State<ParticleBurst> with SingleTickerProviderStateMixin {
  late AnimationController _ctl;
  final List<_Particle> _particles = [];
  final Random _r = Random();

  @override
  void initState() {
    super.initState();
    _ctl = AnimationController(vsync: this, duration: widget.duration);
    if (widget.active) _explode();
  }

  @override
  void didUpdateWidget(ParticleBurst old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) _explode();
  }

  void _explode() {
    _particles.clear();
    for (int i = 0; i < widget.particleCount; i++) {
      final angle = _r.nextDouble() * pi * 2;
      final speed = 60 + _r.nextDouble() * 120;
      _particles.add(_Particle(
        vx: cos(angle) * speed, vy: sin(angle) * speed,
        radius: 3 + _r.nextDouble() * 4,
        delay: _r.nextDouble() * 0.2,
      ));
    }
    _ctl.forward(from: 0);
  }

  @override
  void dispose() { _ctl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctl,
      builder: (ctx, _) {
        return CustomPaint(
          size: Size.square(widget.size),
          painter: _Painter(_particles, widget.color, _ctl.value),
        );
      },
    );
  }
}

class _Particle {
  final double vx, vy, radius, delay;
  _Particle({required this.vx, required this.vy, required this.radius, required this.delay});
}

class _Painter extends CustomPainter {
  _Painter(this.particles, this.color, this.t);
  final List<_Particle> particles;
  final Color color;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    for (final p in particles) {
      final tt = (t - p.delay).clamp(0, 1).toDouble();
      final x = cx + p.vx * tt;
      final y = cy + p.vy * tt + 60 * tt * tt;
      final paint = Paint()..color = color.withOpacity(1 - tt);
      canvas.drawCircle(Offset(x, y), p.radius * (1 - tt * 0.5), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _Painter oldDelegate) => oldDelegate.t != t;
}

/// Skor sıçraması — combo ve büyük temizliklerde
class FloatingText extends StatefulWidget {
  const FloatingText({super.key, required this.text, required this.color, this.fontSize = 28});
  final String text;
  final Color color;
  final double fontSize;
  @override
  State<FloatingText> createState() => _FloatingTextState();
}

class _FloatingTextState extends State<FloatingText> with SingleTickerProviderStateMixin {
  late AnimationController _ctl;

  @override
  void initState() {
    super.initState();
    _ctl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..forward();
  }
  @override
  void dispose() { _ctl.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(animation: _ctl, builder: (ctx, _) {
      final t = _ctl.value;
      return Opacity(
        opacity: (1 - t).clamp(0, 1),
        child: Transform.translate(
          offset: Offset(0, -50 * t),
          child: Transform.scale(
            scale: 0.6 + 0.6 * Curves.elasticOut.transform(t.clamp(0, 1)),
            child: Text(
              widget.text,
              style: TextStyle(
                color: widget.color, fontSize: widget.fontSize,
                fontWeight: FontWeight.w900,
                shadows: const [Shadow(color: Colors.black54, blurRadius: 8, offset: Offset(2,2))],
              ),
            ),
          ),
        ),
      );
    });
  }
}
