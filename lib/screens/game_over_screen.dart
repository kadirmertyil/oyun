// ============================================================================
// NEXORA - Game Over Screen
// ============================================================================
import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../widgets/nexora_logo.dart';

class GameOverScreen extends StatelessWidget {
  const GameOverScreen({
    super.key,
    required this.score,
    required this.highScore,
    required this.onRestart,
    required this.onHome,
  });

  final int score;
  final int highScore;
  final VoidCallback onRestart;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final bool isNewBest = score >= highScore && score > 0;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Center(
        child: Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                Color(0xFF1A0B3D),
                Color(0xFF0E0420),
              ],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: NexoraColors.border, width: 1.2),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: NexoraColors.accentAlt.withOpacity(0.45),
                blurRadius: 32,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const NexoraLogo(size: 86, showWordmark: false),
              const SizedBox(height: 12),
              const Text(
                'COSMOS COLLAPSED',
                style: TextStyle(
                  fontSize: 14,
                  letterSpacing: 4,
                  fontWeight: FontWeight.w900,
                  color: NexoraColors.accentAlt,
                ),
              ),
              const SizedBox(height: 22),
              if (isNewBest)
                const Padding(
                  padding: EdgeInsets.only(bottom: 6),
                  child: Text(
                    '★ NEW HIGH SCORE ★',
                    style: TextStyle(
                      fontSize: 12,
                      letterSpacing: 4,
                      fontWeight: FontWeight.w800,
                      color: NexoraColors.novaGlow,
                    ),
                  ),
                ),
              Text(
                score.toString(),
                style: const TextStyle(
                  fontSize: 64,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  shadows: <Shadow>[
                    Shadow(color: NexoraColors.accent, blurRadius: 24),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'BEST  $highScore',
                style: const TextStyle(
                  fontSize: 11,
                  letterSpacing: 4,
                  color: NexoraColors.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 28),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _btn(
                      label: 'HOME',
                      onTap: onHome,
                      filled: false,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _btn(
                      label: 'PLAY AGAIN',
                      onTap: onRestart,
                      filled: true,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _btn({
    required String label,
    required VoidCallback onTap,
    required bool filled,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: filled
              ? const LinearGradient(
                  colors: <Color>[
                    NexoraColors.accent,
                    NexoraColors.accentAlt,
                  ],
                )
              : null,
          border: Border.all(
            color: filled ? Colors.transparent : NexoraColors.border,
          ),
          boxShadow: <BoxShadow>[
            if (filled)
              BoxShadow(
                color: NexoraColors.accent.withOpacity(0.45),
                blurRadius: 18,
                spreadRadius: 1,
              ),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            letterSpacing: 3,
            fontWeight: FontWeight.w900,
            color: filled ? Colors.white : NexoraColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
