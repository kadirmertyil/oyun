import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'animated_button.dart';

/// Game ekranı için pause/duraklat ekranı.
class PauseOverlay extends StatelessWidget {
  const PauseOverlay({
    super.key,
    required this.onResume,
    required this.onRestart,
    required this.onQuit,
  });

  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onQuit;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.7),
      body: Center(
        child: Container(
          padding: const EdgeInsets.all(24),
          margin: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.panel, AppColors.panelLight],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.accent.withOpacity(0.3)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.pause_circle_filled_rounded,
                size: 72, color: AppColors.accent),
              const SizedBox(height: 12),
              const Text('DURAKLATILDI',
                style: TextStyle(color: AppColors.textHi,
                  fontSize: 24, fontWeight: FontWeight.w900,
                  letterSpacing: 2)),
              const SizedBox(height: 24),
              AnimatedButton(
                height: 52,
                onTap: onResume,
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.play_arrow_rounded, color: Colors.white),
                    SizedBox(width: 6),
                    Text('DEVAM ET', style: TextStyle(color: Colors.white,
                      fontWeight: FontWeight.w800, letterSpacing: 1)),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              AnimatedButton(
                height: 48,
                color: const Color(0xFFFF8B3D),
                shadow: false,
                onTap: onRestart,
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.refresh_rounded, color: Colors.white),
                    SizedBox(width: 6),
                    Text('YENİDEN BAŞLAT', style: TextStyle(color: Colors.white,
                      fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              AnimatedButton(
                height: 48,
                color: AppColors.danger,
                shadow: false,
                onTap: onQuit,
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.exit_to_app_rounded, color: Colors.white),
                    SizedBox(width: 6),
                    Text('ANA MENÜ', style: TextStyle(color: Colors.white,
                      fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
