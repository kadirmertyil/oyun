import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../models/game_state.dart';
import '../models/player_data.dart';
import '../services/ads_service.dart';
import '../widgets/banner_ad_widget.dart';
import '../widgets/coin_chip.dart';
import '../widgets/game_board.dart';
import '../widgets/power_up_bar.dart';
import '../widgets/score_panel.dart';
import '../widgets/shape_tray.dart';
import 'game_over_screen.dart';
import 'shop_screen.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  bool _navigatedToOver = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Oyuna girerken aralıklı interstitial göster (önceki oyunlardan birikmişse)
      final ads = context.read<AdsService>();
      final games = context.read<PlayerData>().gamesPlayed;
      ads.maybeShowInterstitial(gamesPlayed: games);
    });
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameState>();

    // Game over olduysa bir kere yönlendir
    if (game.isGameOver && !_navigatedToOver) {
      _navigatedToOver = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await game.finalize();
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const GameOverScreen()),
        );
      });
    }

    return Scaffold(
      body: Container(
        decoration: AppTheme.backgroundGradient,
        child: SafeArea(
          child: LayoutBuilder(builder: (ctx, c) {
            // Tahta boyutu hesabı: ekran genişliği - padding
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
                        icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textHi),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Spacer(),
                      CoinChip(onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const ShopScreen()))),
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
                const SizedBox(height: 18),
                // Tepsi
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ShapeTray(cellSize: cell),
                ),
                const SizedBox(height: 14),
                // Power-up'lar
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: PowerUpBar(),
                ),
                const Spacer(),
                const BannerAdWidget(),
              ],
            );
          }),
        ),
      ),
    );
  }
}
