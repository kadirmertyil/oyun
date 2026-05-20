import 'dart:math';
import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Bir blok parçasını tanımlar: hücre koordinatları + renk.
@immutable
class BlockShape {
  final List<Point<int>> cells;
  final Color color;
  final String id;

  const BlockShape({required this.id, required this.cells, required this.color});

  int get width {
    int maxX = 0;
    for (final c in cells) { if (c.x > maxX) maxX = c.x; }
    return maxX + 1;
  }

  int get height {
    int maxY = 0;
    for (final c in cells) { if (c.y > maxY) maxY = c.y; }
    return maxY + 1;
  }

  int get size => cells.length;

  BlockShape withColor(Color color) => BlockShape(id: id, cells: cells, color: color);
}

/// Bütün şekil katalogu — Tetris + Wood Block tarzı çeşitlilik.
/// 30+ farklı şekil ile zengin variasyon.
class BlockShapeLibrary {
  BlockShapeLibrary._();

  static final List<BlockShape> _shapes = [
    // 1x1
    BlockShape(id: 'dot',  cells: const [Point(0,0)], color: AppColors.accent),
    // Yatay
    BlockShape(id: 'h2',   cells: const [Point(0,0), Point(1,0)], color: AppColors.accent),
    BlockShape(id: 'h3',   cells: const [Point(0,0), Point(1,0), Point(2,0)], color: AppColors.accent),
    BlockShape(id: 'h4',   cells: const [Point(0,0), Point(1,0), Point(2,0), Point(3,0)], color: AppColors.accent),
    BlockShape(id: 'h5',   cells: const [Point(0,0), Point(1,0), Point(2,0), Point(3,0), Point(4,0)], color: AppColors.accent),
    // Dikey
    BlockShape(id: 'v2',   cells: const [Point(0,0), Point(0,1)], color: AppColors.accent),
    BlockShape(id: 'v3',   cells: const [Point(0,0), Point(0,1), Point(0,2)], color: AppColors.accent),
    BlockShape(id: 'v4',   cells: const [Point(0,0), Point(0,1), Point(0,2), Point(0,3)], color: AppColors.accent),
    BlockShape(id: 'v5',   cells: const [Point(0,0), Point(0,1), Point(0,2), Point(0,3), Point(0,4)], color: AppColors.accent),
    // Kareler
    BlockShape(id: 'sq2',  cells: const [Point(0,0), Point(1,0), Point(0,1), Point(1,1)], color: AppColors.accent),
    BlockShape(id: 'sq3',  cells: const [
      Point(0,0), Point(1,0), Point(2,0),
      Point(0,1), Point(1,1), Point(2,1),
      Point(0,2), Point(1,2), Point(2,2),
    ], color: AppColors.accent),
    // L şekilleri
    BlockShape(id: 'L1', cells: const [Point(0,0), Point(0,1), Point(1,1)], color: AppColors.accent),
    BlockShape(id: 'L2', cells: const [Point(1,0), Point(0,1), Point(1,1)], color: AppColors.accent),
    BlockShape(id: 'L3', cells: const [Point(0,0), Point(1,0), Point(0,1)], color: AppColors.accent),
    BlockShape(id: 'L4', cells: const [Point(0,0), Point(1,0), Point(1,1)], color: AppColors.accent),
    // Büyük L
    BlockShape(id: 'BL1', cells: const [Point(0,0), Point(0,1), Point(0,2), Point(1,2)], color: AppColors.accent),
    BlockShape(id: 'BL2', cells: const [Point(1,0), Point(1,1), Point(1,2), Point(0,2)], color: AppColors.accent),
    BlockShape(id: 'BL3', cells: const [Point(0,0), Point(1,0), Point(2,0), Point(0,1)], color: AppColors.accent),
    BlockShape(id: 'BL4', cells: const [Point(0,0), Point(1,0), Point(2,0), Point(2,1)], color: AppColors.accent),
    // T-shape
    BlockShape(id: 'T1', cells: const [Point(0,0), Point(1,0), Point(2,0), Point(1,1)], color: AppColors.accent),
    BlockShape(id: 'T2', cells: const [Point(1,0), Point(0,1), Point(1,1), Point(1,2)], color: AppColors.accent),
    BlockShape(id: 'T3', cells: const [Point(1,0), Point(0,1), Point(1,1), Point(2,1)], color: AppColors.accent),
    BlockShape(id: 'T4', cells: const [Point(0,0), Point(0,1), Point(1,1), Point(0,2)], color: AppColors.accent),
    // S/Z
    BlockShape(id: 'S1', cells: const [Point(1,0), Point(2,0), Point(0,1), Point(1,1)], color: AppColors.accent),
    BlockShape(id: 'Z1', cells: const [Point(0,0), Point(1,0), Point(1,1), Point(2,1)], color: AppColors.accent),
    BlockShape(id: 'S2', cells: const [Point(0,0), Point(0,1), Point(1,1), Point(1,2)], color: AppColors.accent),
    BlockShape(id: 'Z2', cells: const [Point(1,0), Point(0,1), Point(1,1), Point(0,2)], color: AppColors.accent),
    // Plus & X
    BlockShape(id: 'plus', cells: const [Point(1,0), Point(0,1), Point(1,1), Point(2,1), Point(1,2)], color: AppColors.accent),
    BlockShape(id: 'X', cells: const [Point(0,0), Point(2,0), Point(1,1), Point(0,2), Point(2,2)], color: AppColors.accent),
    // Diagonal
    BlockShape(id: 'dia', cells: const [Point(0,0), Point(1,1)], color: AppColors.accent),
    BlockShape(id: 'dia3', cells: const [Point(0,0), Point(1,1), Point(2,2)], color: AppColors.accent),
    // Köşeler
    BlockShape(id: 'corner1', cells: const [Point(0,0), Point(1,0), Point(2,0), Point(0,1), Point(0,2)], color: AppColors.accent),
    BlockShape(id: 'corner2', cells: const [Point(0,0), Point(1,0), Point(2,0), Point(2,1), Point(2,2)], color: AppColors.accent),
    BlockShape(id: 'corner3', cells: const [Point(0,2), Point(1,2), Point(2,2), Point(0,0), Point(0,1)], color: AppColors.accent),
    BlockShape(id: 'corner4', cells: const [Point(0,2), Point(1,2), Point(2,2), Point(2,0), Point(2,1)], color: AppColors.accent),
    // U
    BlockShape(id: 'U', cells: const [Point(0,0), Point(0,1), Point(1,1), Point(2,1), Point(2,0)], color: AppColors.accent),
    // Stair
    BlockShape(id: 'stair', cells: const [Point(0,1), Point(1,1), Point(1,0), Point(2,0)], color: AppColors.accent),
  ];

  static final Random _rnd = Random();

  /// Rastgele 3 (veya N) parça üret, seçili skin paletinden renk uygula.
  static List<BlockShape> randomTray([int count = 3, List<Color>? palette]) {
    final pal = (palette != null && palette.isNotEmpty) ? palette : AppColors.blockPalette;
    final out = <BlockShape>[];
    for (var i = 0; i < count; i++) {
      final shape = _shapes[_rnd.nextInt(_shapes.length)];
      final color = pal[_rnd.nextInt(pal.length)];
      out.add(shape.withColor(color));
    }
    return out;
  }

  /// Belirli zorluğa göre ağırlıklı rastgele (zorluk arttıkça büyük şekiller).
  static List<BlockShape> weightedTray(int count, double difficulty01, {List<Color>? palette}) {
    final pal = (palette != null && palette.isNotEmpty) ? palette : AppColors.blockPalette;
    final out = <BlockShape>[];
    for (var i = 0; i < count; i++) {
      // Zorluk arttıkça büyük şekil olasılığı artar
      BlockShape candidate;
      if (_rnd.nextDouble() < (0.30 + 0.50 * difficulty01)) {
        // Büyük şekiller (size>=4)
        final big = _shapes.where((s) => s.size >= 4).toList();
        candidate = big[_rnd.nextInt(big.length)];
      } else {
        candidate = _shapes[_rnd.nextInt(_shapes.length)];
      }
      out.add(candidate.withColor(pal[_rnd.nextInt(pal.length)]));
    }
    return out;
  }

  /// Toplam şekil çeşidi
  static int get totalShapes => _shapes.length;
}
