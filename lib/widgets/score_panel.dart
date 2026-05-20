// ============================================================================
// NEXORA - Score Panel (HUD)
// ============================================================================
import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/game_state.dart';

class ScorePanel extends StatelessWidget {
  const ScorePanel({super.key, required this.state});

  final GameState state;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: NexoraColors.surface.withOpacity(0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: NexoraColors.border),
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: _stat(
                  label: 'SCORE',
                  value: state.score.toString(),
                  color: NexoraColors.accent,
                ),
              ),
              Container(
                height: 28,
                width: 1,
                color: NexoraColors.border,
              ),
              Expanded(
                child: _stat(
                  label: 'BEST',
                  value: state.highScore.toString(),
                  color: NexoraColors.accentAlt,
                ),
              ),
              Container(
                height: 28,
                width: 1,
                color: NexoraColors.border,
              ),
              Expanded(
                child: _stat(
                  label: 'COMBO',
                  value: state.comboMultiplier > 0
                      ? 'x${state.comboMultiplier}'
                      : '—',
                  color: state.comboMultiplier > 1
                      ? NexoraColors.novaGlow
                      : NexoraColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _energyBar(state.energy / state.energyMax),
        ],
      ),
    );
  }

  Widget _stat({
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            letterSpacing: 2.5,
            fontWeight: FontWeight.w700,
            color: NexoraColors.textSecondary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: color,
            letterSpacing: 1,
            shadows: <Shadow>[Shadow(color: color.withOpacity(0.6), blurRadius: 12)],
          ),
        ),
      ],
    );
  }

  Widget _energyBar(double t) {
    final double clamped = t.clamp(0.0, 1.0);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        return Stack(
          children: <Widget>[
            Container(
              height: 14,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.45),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: NexoraColors.border),
              ),
            ),
            Container(
              height: 14,
              width: (c.maxWidth - 2) * clamped,
              margin: const EdgeInsets.all(1),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: <Color>[
                    NexoraColors.accent,
                    NexoraColors.novaGlow,
                    NexoraColors.accentAlt,
                  ],
                ),
                borderRadius: BorderRadius.circular(7),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: NexoraColors.accent.withOpacity(0.55),
                    blurRadius: 10,
                  ),
                ],
              ),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Text(
                  clamped >= 1.0 ? 'CASCADE READY — TAP ★' : 'ENERGY',
                  style: TextStyle(
                    fontSize: 9,
                    letterSpacing: 2,
                    fontWeight: FontWeight.w700,
                    color: Colors.white.withOpacity(0.95),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
