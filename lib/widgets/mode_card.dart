import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/theme.dart';

/// Mod seçim ekranındaki kart.
class ModeCard extends StatelessWidget {
  const ModeCard({
    super.key,
    required this.mode,
    required this.onTap,
    this.locked = false,
    this.tag,
    this.gradient,
  });

  final GameMode mode;
  final VoidCallback onTap;
  final bool locked;
  final String? tag;
  final List<Color>? gradient;

  @override
  Widget build(BuildContext context) {
    final colors = gradient ?? _gradientFor(mode);
    return InkWell(
      onTap: locked ? null : onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        height: 130,
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: colors.first.withOpacity(0.4), blurRadius: 18, offset: const Offset(0, 6))],
          border: Border.all(color: Colors.white.withOpacity(0.10)),
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 64, height: 64,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(mode.icon, size: 36, color: Colors.white),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(mode.title.toUpperCase(),
                          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 1)),
                        const SizedBox(height: 4),
                        Text(mode.subtitle, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                  ),
                  if (!locked)
                    const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 32)
                  else
                    const Icon(Icons.lock_rounded, color: Colors.white70, size: 28),
                ],
              ),
            ),
            if (tag != null)
              Positioned(
                right: 10, top: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.gold,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(tag!, style: const TextStyle(
                    color: Colors.black87, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<Color> _gradientFor(GameMode m) {
    switch (m) {
      case GameMode.classic: return const [AppColors.accent, AppColors.accent2];
      case GameMode.adventure: return const [Color(0xFF134E5E), Color(0xFF71B280)];
      case GameMode.timeAttack: return const [Color(0xFFFF512F), Color(0xFFDD2476)];
      case GameMode.zen: return const [Color(0xFF11998E), Color(0xFF38EF7D)];
      case GameMode.daily: return const [Color(0xFFFF8008), Color(0xFFFFC837)];
      case GameMode.bossBattle: return const [Color(0xFF8E2DE2), Color(0xFF4A00E0)];
    }
  }
}
