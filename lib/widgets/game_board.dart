import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../models/block_shape.dart';
import '../models/game_state.dart';
import 'block_cell.dart';

/// 8x8 oyun tahtası — drag-target + hammer/bomb hedefleme.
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
    final boardThemeBg = BoardThemeCatalog.byId(game.playerData.selectedTheme)!.boardBg;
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
                color: boardThemeBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
              ),
              child: GestureDetector(
                onTapUp: (details) => _onTap(details, cell, game),
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  itemCount: GameConstants.boardSize * GameConstants.boardSize,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: GameConstants.boardSize,
                  ),
                  itemBuilder: (ctx, i) {
                    final x = i % GameConstants.boardSize;
                    final y = i ~/ GameConstants.boardSize;
                    final cellColor = game.board[y][x];
                    Color? previewColor;
                    bool invalid = false;
                    if (game.previewCells != null) {
                      final inPreview = game.previewCells!.any((p) => p.x == x && p.y == y);
                      if (inPreview) {
                        previewColor = AppColors.accent;
                        invalid = !game.previewValid;
                      }
                    }
                    final glow = game.lastClearedCells.any((p) => p.x == x && p.y == y);
                    Widget cellWidget;
                    if (cellColor != null) {
                      cellWidget = BlockCell(color: cellColor, glow: glow);
                    } else if (previewColor != null) {
                      cellWidget = BlockCell(color: previewColor, isPreview: true, isInvalid: invalid);
                    } else {
                      cellWidget = const BlockCell(color: null);
                    }
                    // Hammer/Bomb modunda hedeflenebilir hücreler highlight
                    if (game.hammerMode && cellColor != null) {
                      cellWidget = Stack(children: [
                        cellWidget,
                        Container(
                          margin: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.danger, width: 2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ]);
                    }
                    if (game.bombMode) {
                      cellWidget = Stack(children: [
                        cellWidget,
                        Container(
                          margin: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.warning, width: 1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ]);
                    }
                    return cellWidget;
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _onTap(TapUpDetails details, double cell, GameState game) {
    if (!game.hammerMode && !game.bombMode) return;
    final box = _boardKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    final local = box.globalToLocal(details.globalPosition);
    final gx = (local.dx / cell).floor();
    final gy = (local.dy / cell).floor();
    if (gx < 0 || gx >= GameConstants.boardSize || gy < 0 || gy >= GameConstants.boardSize) return;
    if (game.hammerMode) {
      game.useHammer(gx, gy);
    } else if (game.bombMode) {
      game.useBomb(centerX: gx, centerY: gy);
    }
  }

  Point<int>? _toGrid(Offset globalOffset, double cellSize, BlockShape shape) {
    final box = _boardKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return null;
    final local = box.globalToLocal(globalOffset);
    final gx = ((local.dx) / cellSize).floor();
    final gy = ((local.dy) / cellSize).floor();
    final maxX = GameConstants.boardSize - shape.width;
    final maxY = GameConstants.boardSize - shape.height;
    return Point(gx.clamp(0, maxX), gy.clamp(0, maxY));
  }
}

class TrayDragData {
  final int trayIndex;
  final BlockShape shape;
  TrayDragData(this.trayIndex, this.shape);
}
