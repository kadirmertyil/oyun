import 'package:flutter/material.dart';

import '../models/block_shape.dart';
import 'block_cell.dart';

/// Bir BlockShape'i bir grid içinde küçük olarak çizer (tepsi & sürükleme için).
class ShapePreview extends StatelessWidget {
  const ShapePreview({
    super.key,
    required this.shape,
    required this.cellSize,
    this.opacity = 1.0,
  });

  final BlockShape shape;
  final double cellSize;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final w = shape.width * cellSize;
    final h = shape.height * cellSize;
    return Opacity(
      opacity: opacity,
      child: SizedBox(
        width: w, height: h,
        child: Stack(
          children: [
            for (final c in shape.cells)
              Positioned(
                left: c.x * cellSize,
                top: c.y * cellSize,
                width: cellSize,
                height: cellSize,
                child: BlockCell(color: shape.color),
              ),
          ],
        ),
      ),
    );
  }
}
