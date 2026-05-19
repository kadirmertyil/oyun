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
class BlockShapeLibrary {
  BlockShapeLibrary._();

  static List<BlockShape> _shapes = [
    // 1x1 single
    BlockShape(id: 'dot',  cells: const [Point(0,0)], color: AppColors.accent),
    // 1x2
    BlockShape(id: 'h2',   cells: const [Point(0,0), Point(1,0)], color: AppColors.accent),
    // 1x3
    BlockShape(id: 'h3',   cells: const [Point(0,0), Point(1,0), Point(2,0)], color: AppColors.accent),
    // 1x4
    BlockShape(id: 'h4',   cells: const [Point(0,0), Point(1,0), Point(2,0), Point(3,0)], color: AppColors.accent),
    // 1x5
    BlockShape(id: 'h5',   cells: const [Point(0,0), Point(1,0), Point(2,0), Point(3,0), Point(4,0)], color: AppColors.accent),
    // 2x1
    BlockShape(id: 'v2',   cells: const [Point(0,0), Point(0,1)], color: AppColors.accent),
    // 3x1
    BlockShape(id: 'v3',   cells: const [Point(0,0), Point(0,1), Point(0,2)], color: AppColors.accent),
    // 4x1
    BlockShape(id: 'v4',   cells: const [Point(0,0), Point(0,1), Point(0,2), Point(0,3)], color: AppColors.accent),
    // 5x1
    BlockShape(id: 'v5',   cells: const [Point(0,0), Point(0,1), Point(0,2), Point(0,3), Point(0,4)], color: AppColors.accent),
    // 2x2 square
    BlockShape(id: 'sq2',  cells: const [Point(0,0), Point(1,0), Point(0,1), Point(1,1)], color: AppColors.accent),
    // 3x3 square
    BlockShape(id: 'sq3',  cells: const [
      Point(0,0), Point(1,0), Point(2,0),
      Point(0,1), Point(1,1), Point(2,1),
      Point(0,2), Point(1,2), Point(2,2),
    ], color: AppColors.accent),
    // L shapes (4 variants)
    BlockShape(id: 'L1', cells: const [Point(0,0), Point(0,1), Point(1,1)], color: AppColors.accent),
    BlockShape(id: 'L2', cells: const [Point(1,0), Point(0,1), Point(1,1)], color: AppColors.accent),
    BlockShape(id: 'L3', cells: const [Point(0,0), Point(1,0), Point(0,1)], color: AppColors.accent),
    BlockShape(id: 'L4', cells: const [Point(0,0), Point(1,0), Point(1,1)], color: AppColors.accent),
    // L 3-len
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
    // Plus
    BlockShape(id: 'plus', cells: const [Point(1,0), Point(0,1), Point(1,1), Point(2,1), Point(1,2)], color: AppColors.accent),
    // Diagonal stair (2x2 corner)
    BlockShape(id: 'dia', cells: const [Point(0,0), Point(1,1)], color: AppColors.accent),
    // Big I (2-thick row 2x2 already, no need)
  ];

  static final Random _rnd = Random();

  /// Rastgele 3 (veya N) parça üret. Kolaylık için renkler de rastgele atanır.
  static List<BlockShape> randomTray([int count = 3]) {
    final out = <BlockShape>[];
    for (var i = 0; i < count; i++) {
      final shape = _shapes[_rnd.nextInt(_shapes.length)];
      final color = AppColors.blockPalette[_rnd.nextInt(AppColors.blockPalette.length)];
      out.add(shape.withColor(color));
    }
    return out;
  }
}
