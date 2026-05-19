import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../models/game_state.dart';
import 'game_board.dart';
import 'shape_preview.dart';

/// Alt tepsi: 3 parça gösterir, sürüklenebilir.
class ShapeTray extends StatelessWidget {
  const ShapeTray({super.key, required this.cellSize});

  /// Tahtanın hücre boyutu (sürüklenirken aynısını kullan ki ölçek sabit kalsın).
  final double cellSize;

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameState>();
    final small = cellSize * 0.65;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: AppTheme.panelDecoration,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(game.tray.length, (i) {
          final shape = game.tray[i];
          if (shape == null) {
            return SizedBox(width: cellSize * 4, height: cellSize * 3);
          }
          final preview = ShapePreview(shape: shape, cellSize: small);
          return Draggable<TrayDragData>(
            data: TrayDragData(i, shape),
            feedback: Material(
              color: Colors.transparent,
              child: Transform.scale(
                scale: cellSize / small,
                alignment: Alignment.topLeft,
                child: ShapePreview(shape: shape, cellSize: small),
              ),
            ),
            childWhenDragging: Opacity(opacity: 0.25, child: preview),
            onDragStarted: () => game.audio.hapticSelect(),
            onDragEnd: (_) => game.clearPreview(),
            child: preview,
          );
        }),
      ),
    );
  }
}
