import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../models/game_state.dart';
import '../models/player_data.dart';
import '../services/ads_service.dart';
import '../services/quest_service.dart';
import '../widgets/avatar_widget.dart';
import '../widgets/banner_ad_widget.dart';
import '../widgets/coin_chip.dart';
import '../widgets/game_board.dart';
import '../widgets/power_up_bar.dart';
import '../widgets/score_panel.dart';
import '../widgets/shape_tray.dart';
import '../widgets/pause_overlay.dart';
import 'game_over_screen.dart';
import 'home_screen.dart';
import 'shop_screen.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  bool _navigatedToOver = false;
  bool _paused = false;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    final game = context.read<GameState>();
    final quests = context.read<QuestService>();
    game.onQuestEvent = ({String metric = '', int amount = 0}) {
      if (metric.isNotEmpty) quests.track(metric, amount);
    };

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ads = context.read<AdsService>();
      final games = context.read<PlayerData>().gamesPlayed;
      ads.maybeShowInterstitial(gamesPlayed: games);
    });

    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _paused) return;
      final g = context.read<GameState>();
      g.tickSecond();
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameState>();
    final player = context.watch<PlayerData>();

    if ((game.isGameOver || game.goalReached) && !_navigatedToOver) {
      _navigatedToOver = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await game.finalize();
        if (!mounted) return;
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const GameOverScreen()));
      });
    }

    if (_paused) {
      return PauseOverlay(
        onResume: () => setState(() => _paused = false),
        onRestart: () {
          setState(() => _paused = false);
          context.read<GameState>().newGame(mode: context.read<GameState>().mode);
        },
        onQuit: () {
          Navigator.pushAndRemoveUntil(context,
            MaterialPageRoute(builder: (_) => const HomeScreen()), (_) => false);
        },
      );
    }

    return Scaffold(
      body: Container(
        decoration: AppTheme.backgroundFor(player.selectedTheme),
        child: SafeArea(
          child: LayoutBuilder(builder: (ctx, c) {
            final boardSize = (c.maxWidth - 32).clamp(0.0, 480.0);
            final cell = boardSize / GameConstants.boardSize;
            return Column(
              children: [
                // Üst bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 16, 4),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.pause_rounded, color: AppColors.textHi),
                        onPressed: () => setState(() => _paused = true),
                      ),
                      const SizedBox(width: 4),
                      CharacterPortrait(characterId: player.selectedCharacter, size: 36),
                      const Spacer(),
                      const CurrencyBar(showEnergy: false),
                      const SizedBox(width: 6),
                      IconButton(
                        icon: const Icon(Icons.shopping_cart_rounded, color: AppColors.textHi, size: 22),
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ShopScreen())),
                      ),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: ScorePanel(),
                ),
                // Tahta
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SizedBox(width: boardSize, height: boardSize, child: const GameBoard()),
                ),
                const SizedBox(height: 16),
                // Tepsi
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ShapeTray(cellSize: cell),
                ),
                const SizedBox(height: 12),
                // Power-up'lar
                const PowerUpBar(),
                const Spacer(),
                const BannerAdWidget(),
              ],
            );
          }),
        ),
      ),
    );
  }

  Future<void> _confirmExit(BuildContext context) async {
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Oyundan çık?'),
        content: const Text('Mevcut oyun kaybolacak. Devam etmek istiyor musun?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Vazgeç')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Çık')),
        ],
      ),
    );
    if (shouldExit == true && mounted) Navigator.pop(context);
  }
}
