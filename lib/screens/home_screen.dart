// ============================================================================
// NEXORA - Home Screen
// ============================================================================
import 'package:flutter/material.dart';

import '../app.dart';
import '../core/theme.dart';
import '../widgets/cosmic_background.dart';
import '../widgets/nexora_logo.dart';
import 'game_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    final int hi = services.storage.highScore;
    final int games = services.storage.gamesPlayed;
    final int bestCascade = services.storage.bestCascade;

    return Scaffold(
      body: CosmicBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: <Widget>[
                const SizedBox(height: 20),
                const NexoraLogo(size: 160, tagline: 'CASCADE  THE  COSMOS'),
                const SizedBox(height: 36),
                _statsCard(hi, games, bestCascade),
                const Spacer(),
                _PlayButton(
                  onTap: () => Navigator.of(context).push(
                    PageRouteBuilder<void>(
                      pageBuilder: (_, __, ___) => const GameScreen(),
                      transitionsBuilder:
                          (_, Animation<double> a, __, Widget child) =>
                              FadeTransition(opacity: a, child: child),
                      transitionDuration: const Duration(milliseconds: 350),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                _howToPlay(context),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statsCard(int hi, int games, int bestCascade) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: NexoraColors.surface.withOpacity(0.55),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: NexoraColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: <Widget>[
          _stat('HI-SCORE', hi.toString(), NexoraColors.accent),
          _stat('GAMES', games.toString(), NexoraColors.textPrimary),
          _stat('BEST CASCADE', bestCascade.toString(), NexoraColors.accentAlt),
        ],
      ),
    );
  }

  Widget _stat(String label, String value, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          label,
          style: const TextStyle(
            fontSize: 9,
            letterSpacing: 2,
            color: NexoraColors.textSecondary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: color,
            letterSpacing: 1,
            shadows: <Shadow>[
              Shadow(color: color.withOpacity(0.45), blurRadius: 12),
            ],
          ),
        ),
      ],
    );
  }

  Widget _howToPlay(BuildContext context) {
    return GestureDetector(
      onTap: () => _showHowTo(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: NexoraColors.border),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.help_outline, size: 16, color: NexoraColors.textSecondary),
            SizedBox(width: 6),
            Text(
              'HOW  TO  PLAY',
              style: TextStyle(
                fontSize: 11,
                letterSpacing: 2,
                color: NexoraColors.textSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showHowTo(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (BuildContext ctx) {
        return Dialog(
          backgroundColor: NexoraColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: NexoraColors.border),
          ),
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  'HOW TO PLAY',
                  style: TextStyle(
                    fontSize: 16,
                    letterSpacing: 3,
                    fontWeight: FontWeight.w900,
                    color: NexoraColors.accent,
                  ),
                ),
                const SizedBox(height: 14),
                _rule(Icons.touch_app, 'Tap a gem to clear all connected same-color gems.'),
                _rule(Icons.bolt, 'Bigger groups = more score (n × (n−1) × 10 × combo).'),
                _rule(Icons.star, 'Clear 6+ at once to spawn a NOVA gem (clears row & column).'),
                _rule(Icons.flash_on,
                    'Fill the Energy bar, then tap the ★ to arm CASCADE: any tap clears all gems of that color.'),
                _rule(Icons.warning_amber, 'When no group of 2+ exists, the cosmos collapses. Game over.'),
                const SizedBox(height: 18),
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Text(
                      'GOT IT',
                      style: TextStyle(
                        color: NexoraColors.accent,
                        letterSpacing: 3,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _rule(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 18, color: NexoraColors.accentAlt),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                color: NexoraColors.textPrimary,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayButton extends StatefulWidget {
  const _PlayButton({required this.onTap});
  final VoidCallback onTap;

  @override
  State<_PlayButton> createState() => _PlayButtonState();
}

class _PlayButtonState extends State<_PlayButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (BuildContext context, Widget? _) {
        final double t = _c.value;
        return GestureDetector(
          onTap: widget.onTap,
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 56, vertical: 18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(40),
              gradient: const LinearGradient(
                colors: <Color>[NexoraColors.accent, NexoraColors.accentAlt],
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: NexoraColors.accent.withOpacity(0.4 + 0.4 * t),
                  blurRadius: 30,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: const Text(
              'PLAY',
              style: TextStyle(
                fontSize: 24,
                letterSpacing: 8,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ),
        );
      },
    );
  }
}
