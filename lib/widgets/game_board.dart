import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../models/block_shape.dart';
import '../models/game_state.dart';
import 'block_cell.dart';

/// 8x8 oyun tahtası — drag-target.
class GameBoard extends StatefulWidget {
  const GameBoard({super.key});

  @override
  State<GameBoard> createState() => _GameBoardState();
}

class _GameBoardState extends State<GameBoard> {
  final GlobalKey _boardKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameState>();
    return LayoutBuilder(
      builder: (ctx, c) {
        final size = c.maxWidth;
        final cell = size / GameConstants.boardSize;
        return DragTarget<TrayDragData>(
          onWillAcceptWithDetails: (details) {
            final pos = _toGrid(details.offset, cell, details.data.shape);
            if (pos == null) return false;
            game.setPreview(details.data.shape, pos.x, pos.y);
            return true;
          },
          onLeave: (_) => game.clearPreview(),
          onAcceptWithDetails: (details) {
            final pos = _toGrid(details.offset, cell, details.data.shape);
            if (pos == null) return;
            final ok = game.tryPlace(details.data.trayIndex, pos.x, pos.y);
            if (!ok) game.clearPreview();
          },
          builder: (ctx, _, __) {
            return Container(
              key: _boardKey,
              width: size, height: size,
              decoration: BoxDecoration(
                color: AppColors.bgDeep,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
              ),
              child: Stack(
                children: [
                  // Grid arka planı
                  GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    itemCount: GameConstants.boardSize * GameConstants.boardSize,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: GameConstants.boardSize,
                    ),
                    itemBuilder: (ctx, i) {
                      final x = i % GameConstants.boardSize;
                      final y = i ~/ GameConstants.boardSize;
                      final c = game.board[y][x];
                      // Preview overlay?
                      Color? previewColor;
                      bool invalid = false;
                      if (game.previewCells != null) {
                        final inPreview = game.previewCells!.any((p) => p.x == x && p.y == y);
                        if (inPreview) {
                          previewColor = AppColors.accent;
                          invalid = !game.previewValid;
                        }
                      }
                      if (c != null) {
                        return BlockCell(color: c, glow: game.lastClearedCells.any((p) => p.x == x && p.y == y));
                      }
                      if (previewColor != null) {
                        return BlockCell(color: previewColor, isPreview: true, isInvalid: invalid);
                      }
                      return const BlockCell(color: null);
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  /// Drag offset (global) -> tahtadaki sol-üst hücre (local grid x,y).
  Point<int>? _toGrid(Offset globalOffset, double cellSize, BlockShape shape) {
    final box = _boardKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return null;
    final local = box.globalToLocal(globalOffset);
    // Shape'in render offset'i: parça widget'i üstte gösteriliyor; sol-üst köşe burada.
    // Kullanıcı parmağının altındaki hücrenin parçanın yaklaşık ortasına denk gelmesi için 0.5 ofset:
    final gx = ((local.dx) / cellSize).floor();
    final gy = ((local.dy) / cellSize).floor();
    final maxX = GameConstants.boardSize - shape.width;
    final maxY = GameConstants.boardSize - shape.height;
    return Point(gx.clamp(0, maxX), gy.clamp(0, maxY));
  }
}

/// Tepsiden sürüklenen veriyi kapsar.
class TrayDragData {
  final int trayIndex;
  final BlockShape shape;
  TrayDragData(this.trayIndex, this.shape);
}
