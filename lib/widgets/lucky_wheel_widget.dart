import 'dart:math';
import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/lucky_wheel.dart';

/// Animasyonlu Şans Çarkı widget'ı.
class LuckyWheel extends StatefulWidget {
  const LuckyWheel({
    super.key,
    required this.size,
    required this.targetIndex,
    required this.onSpinComplete,
    required this.spinning,
  });

  final double size;
  final int targetIndex; // hangi dilime düşmeli
  final VoidCallback onSpinComplete;
  final bool spinning;

  @override
  State<LuckyWheel> createState() => _LuckyWheelState();
}

class _LuckyWheelState extends State<LuckyWheel> with SingleTickerProviderStateMixin {
  late AnimationController _ctl;
  late Animation<double> _rotation;
  double _baseAngle = 0;

  @override
  void initState() {
    super.initState();
    _ctl = AnimationController(vsync: this, duration: const Duration(seconds: 4));
    _rotation = Tween<double>(begin: 0, end: 0).animate(_ctl);
    _ctl.addStatusListener((s) {
      if (s == AnimationStatus.completed) {
        widget.onSpinComplete();
      }
    });
  }

  @override
  void didUpdateWidget(LuckyWheel old) {
    super.didUpdateWidget(old);
    if (widget.spinning && !old.spinning) _spin();
  }

  void _spin() {
    final slices = WheelCatalog.slices.length;
    final per = 2 * pi / slices;
    // Hedef dilim çark referansta yukarıyı (0) gösterecek şekilde durmalı.
    // 5 tam tur + targetIndex'in karşıtı dönüş
    final extra = 5 * 2 * pi;
    final stop = -widget.targetIndex * per - per / 2;
    final end = _baseAngle + extra + stop;
    _rotation = Tween<double>(begin: _baseAngle, end: end).animate(
      CurvedAnimation(parent: _ctl, curve: Curves.easeOutCubic),
    );
    _ctl.forward(from: 0);
    _baseAngle = end % (2 * pi);
  }

  @override
  void dispose() { _ctl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _rotation,
      builder: (ctx, _) {
        return Stack(alignment: Alignment.center, children: [
          Transform.rotate(
            angle: _rotation.value,
            child: CustomPaint(
              size: Size.square(widget.size),
              painter: _WheelPainter(),
            ),
          ),
          // Pointer (yukarı bakan üçgen)
          Positioned(
            top: 0,
            child: Container(
              width: 0, height: 0,
              decoration: const BoxDecoration(),
              child: CustomPaint(
                size: const Size(28, 36),
                painter: _PointerPainter(),
              ),
            ),
          ),
          // Merkez disk
          Container(
            width: widget.size * 0.18, height: widget.size * 0.18,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppColors.gold, AppColors.accent2]),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: [BoxShadow(color: AppColors.gold.withOpacity(0.5), blurRadius: 16)],
            ),
            child: const Icon(Icons.casino_rounded, color: Colors.white, size: 28),
          ),
        ]);
      },
    );
  }
}

class _WheelPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final slices = WheelCatalog.slices;
    final per = 2 * pi / slices.length;
    final start = -pi / 2 - per / 2;

    for (int i = 0; i < slices.length; i++) {
      final s = slices[i];
      final paint = Paint()..color = s.color;
      final rect = Rect.fromCircle(center: center, radius: radius);
      canvas.drawArc(rect, start + i * per, per, true, paint);

      final border = Paint()
        ..color = Colors.white.withOpacity(0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      canvas.drawArc(rect, start + i * per, per, true, border);

      // Etiket
      final angle = start + i * per + per / 2;
      final tx = center.dx + cos(angle) * radius * 0.66;
      final ty = center.dy + sin(angle) * radius * 0.66;
      final tp = TextPainter(
        text: TextSpan(text: s.label,
          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900,
            shadows: [Shadow(color: Colors.black54, blurRadius: 2)])),
        textDirection: TextDirection.ltr,
      )..layout();
      canvas.save();
      canvas.translate(tx, ty);
      canvas.rotate(angle + pi / 2);
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      canvas.restore();
    }
    // Dış çerçeve
    final outline = Paint()
      ..color = AppColors.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawCircle(center, radius - 1, outline);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PointerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.gold;
    final path = Path()
      ..moveTo(size.width / 2, size.height)
      ..lineTo(0, 0)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, paint);
    final shadow = Paint()..color = Colors.black54;
    canvas.drawPath(path.shift(const Offset(0, 2)), shadow..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3));
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
