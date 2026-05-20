// ============================================================================
// NEXORA - Game Board Widget
// ============================================================================
import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/game_state.dart';
import 'gem_widget.dart';

class GameBoardWidget extends StatelessWidget {
  const GameBoardWidget({
    super.key,
    required this.state,
    required this.onTapCell,
  });

  final GameState state;
  final void Function(int row, int col) onTapCell;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double w = constraints.maxWidth;
        final double h = constraints.maxHeight;
        // Maintain aspect ratio: cols x rows
        final double cellByWidth = w / state.cols;
        final double cellByHeight = h / state.rows;
        final double cell = cellByWidth < cellByHeight ? cellByWidth : cellByHeight;
        final double boardW = cell * state.cols;
        final double boardH = cell * state.rows;

        return Center(
          child: Container(
            width: boardW + 16,
            height: boardH + 16,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: state.supernovaArmed
                    ? NexoraColors.accentAlt
                    : NexoraColors.border,
                width: state.supernovaArmed ? 2.0 : 1.2,
              ),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  Color(0x661A0B3D),
                  Color(0x66100626),
                ],
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: state.supernovaArmed
                      ? NexoraColors.accentAlt.withOpacity(0.45)
                      : NexoraColors.accent.withOpacity(0.18),
                  blurRadius: 28,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: SizedBox(
              width: boardW,
              height: boardH,
              child: Stack(
                children: <Widget>[
                  _grid(boardW, boardH, cell),
                  for (int r = 0; r < state.rows; r++)
                    for (int c = 0; c < state.cols; c++)
                      _gemTile(r, c, cell),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _grid(double w, double h, double cell) {
    return CustomPaint(
      size: Size(w, h),
      painter: _GridLinesPainter(cell: cell),
    );
  }

  Widget _gemTile(int row, int col, double cell) {
    final int kind = state.cellAt(row, col);
    final bool clearing = state.clearingCells.contains(Cell(row, col));
    return Positioned(
      left: col * cell,
      top: row * cell,
      width: cell,
      height: cell,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: state.isProcessing || state.gameOver
            ? null
            : () => onTapCell(row, col),
        child: GemWidget(
          kind: kind,
          size: cell,
          clearing: clearing,
          armed: state.supernovaArmed && kind != CellKind.empty,
        ),
      ),
    );
  }
}

class _GridLinesPainter extends CustomPainter {
  _GridLinesPainter({required this.cell});
  final double cell;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint p = Paint()
      ..color = NexoraColors.border.withOpacity(0.35)
      ..strokeWidth = 0.5;
    for (double x = 0; x <= size.width + 0.5; x += cell) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    }
    for (double y = 0; y <= size.height + 0.5; y += cell) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
  }

  @override
  bool shouldRepaint(covariant _GridLinesPainter old) => old.cell != cell;
}
