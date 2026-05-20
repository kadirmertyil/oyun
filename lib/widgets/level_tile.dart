import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/level_data.dart';

/// Macera ekranı için level tile.
class LevelTile extends StatelessWidget {
  const LevelTile({
    super.key,
    required this.level,
    required this.stars,
    required this.locked,
    required this.current,
    required this.onTap,
  });

  final LevelData level;
  final int stars;        // 0..3
  final bool locked;
  final bool current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = locked ? AppColors.panel : (current ? AppColors.gold : AppColors.accent);
    return InkWell(
      onTap: locked ? null : onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [color, color.withOpacity(0.7)]),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: current ? AppColors.gold : Colors.white.withOpacity(0.12), width: current ? 3 : 1),
          boxShadow: current ? [BoxShadow(color: color.withOpacity(0.6), blurRadius: 14, spreadRadius: 1)] : null,
        ),
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (locked)
              const Icon(Icons.lock_rounded, color: Colors.white60, size: 20)
            else
              Text('${level.id}', style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18, letterSpacing: -0.5)),
            const SizedBox(height: 4),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(3, (i) {
              return Icon(
                i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
                color: i < stars ? AppColors.gold : Colors.white24,
                size: 12,
              );
            })),
          ],
        ),
      ),
    );
  }
}
