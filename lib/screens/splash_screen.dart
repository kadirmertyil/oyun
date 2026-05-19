import 'dart:async';
import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _ctl;

  @override
  void initState() {
    super.initState();
    _ctl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1300))..forward();
    Timer(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    });
  }

  @override
  void dispose() { _ctl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: AppTheme.backgroundGradient,
        child: Center(
          child: AnimatedBuilder(
            animation: _ctl,
            builder: (ctx, _) {
              final t = Curves.elasticOut.transform(_ctl.value);
              return Opacity(
                opacity: _ctl.value,
                child: Transform.scale(
                  scale: 0.7 + 0.3 * t,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 120, height: 120,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft, end: Alignment.bottomRight,
                            colors: [AppColors.accent, AppColors.accent2],
                          ),
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: [
                            BoxShadow(color: AppColors.accent.withOpacity(0.6), blurRadius: 40, spreadRadius: 4),
                          ],
                        ),
                        child: const Icon(Icons.grid_view_rounded, size: 64, color: Colors.white),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'BlockBlast',
                        style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: AppColors.textHi, letterSpacing: -1),
                      ),
                      const Text(
                        'MANIA',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.gold, letterSpacing: 8),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
