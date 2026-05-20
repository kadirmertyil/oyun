// ============================================================================
// NEXORA - Game Screen
// ============================================================================
import 'package:flutter/material.dart';

import '../app.dart';
import '../core/theme.dart';
import '../models/game_state.dart';
import '../widgets/cosmic_background.dart';
import '../widgets/game_board.dart';
import '../widgets/score_panel.dart';
import 'game_over_screen.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final GameState _state;
  bool _shownGameOver = false;

  @override
  void initState() {
    super.initState();
    _state = GameState(storage: AppScope.of(context, listen: false).storage);
    _state.newGame();
    _state.addListener(_onChange);
  }

  void _onChange() {
    if (_state.gameOver && !_shownGameOver) {
      _shownGameOver = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.of(context).push(
          PageRouteBuilder<void>(
            opaque: false,
            barrierColor: Colors.black54,
            pageBuilder: (_, __, ___) => GameOverScreen(
              score: _state.score,
              highScore: _state.highScore,
              onRestart: () {
                Navigator.of(context).pop();
                _shownGameOver = false;
                _state.newGame();
              },
              onHome: () {
                Navigator.of(context).pop(); // pop game over
                Navigator.of(context).pop(); // back to home
              },
            ),
            transitionsBuilder: (_, Animation<double> a, __, Widget child) =>
                FadeTransition(opacity: a, child: child),
          ),
        );
      });
    }
  }

  @override
  void dispose() {
    _state.removeListener(_onChange);
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CosmicBackground(
        child: SafeArea(
          child: AnimatedBuilder(
            animation: _state,
            builder: (BuildContext context, Widget? _) {
              return Column(
                children: <Widget>[
                  _topBar(),
                  const SizedBox(height: 8),
                  ScorePanel(state: _state),
                  const SizedBox(height: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: GameBoardWidget(
                        state: _state,
                        onTapCell: (int r, int c) =>
                            _state.handleTap(r, c),
                      ),
                    ),
                  ),
                  _bottomBar(),
                  const SizedBox(height: 12),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: <Widget>[
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.chevron_left,
                color: NexoraColors.textPrimary, size: 28),
          ),
          const Spacer(),
          const Text(
            'NEXORA',
            style: TextStyle(
              color: NexoraColors.textPrimary,
              fontWeight: FontWeight.w900,
              letterSpacing: 8,
              fontSize: 16,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () => _confirmRestart(),
            icon: const Icon(Icons.refresh,
                color: NexoraColors.textPrimary, size: 24),
          ),
        ],
      ),
    );
  }

  Widget _bottomBar() {
    final bool ready = _state.canActivateSupernova;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _hint(_state),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: ready ? _state.armSupernova : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: ready
                    ? const LinearGradient(
                        colors: <Color>[
                          NexoraColors.novaGlow,
                          NexoraColors.accentAlt,
                        ],
                      )
                    : null,
                color: ready ? null : Colors.white.withOpacity(0.04),
                border: Border.all(
                  color: ready
                      ? NexoraColors.novaGlow
                      : NexoraColors.border,
                  width: 2,
                ),
                boxShadow: <BoxShadow>[
                  if (ready)
                    BoxShadow(
                      color: NexoraColors.novaGlow.withOpacity(0.6),
                      blurRadius: 20,
                      spreadRadius: 1,
                    ),
                ],
              ),
              child: Icon(
                _state.supernovaArmed ? Icons.flash_on : Icons.star,
                color: ready ? Colors.white : NexoraColors.textSecondary,
                size: 32,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _hint(GameState s) {
    String text;
    if (s.gameOver) {
      text = 'COSMOS COLLAPSED';
    } else if (s.supernovaArmed) {
      text = 'CASCADE ARMED — TAP ANY GEM';
    } else if (s.canActivateSupernova) {
      text = 'CASCADE READY';
    } else if (s.lastClearSize >= 6) {
      text = 'NOVA SPAWNED!';
    } else if (s.lastClearSize > 0) {
      text = 'CHAIN +${s.lastClearSize}';
    } else {
      text = 'TAP CONNECTED GEMS';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: NexoraColors.surface.withOpacity(0.55),
        border: Border.all(color: NexoraColors.border),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 12,
          letterSpacing: 2,
          fontWeight: FontWeight.w700,
          color: NexoraColors.textPrimary,
        ),
      ),
    );
  }

  Future<void> _confirmRestart() async {
    if (_state.isProcessing) return;
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        backgroundColor: NexoraColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: NexoraColors.border),
        ),
        title: const Text(
          'Restart cosmos?',
          style: TextStyle(color: NexoraColors.textPrimary),
        ),
        content: const Text(
          'This will reset the current run. Score will be lost if it’s not a new high.',
          style: TextStyle(color: NexoraColors.textSecondary),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('CANCEL',
                style: TextStyle(color: NexoraColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('RESTART',
                style: TextStyle(color: NexoraColors.accent)),
          ),
        ],
      ),
    );
    if (ok == true) {
      _shownGameOver = false;
      _state.newGame();
    }
  }
}
