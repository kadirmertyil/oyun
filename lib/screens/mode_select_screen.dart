import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../models/boss_data.dart';
import '../models/game_state.dart';
import '../models/player_data.dart';
import '../widgets/banner_ad_widget.dart';
import '../widgets/coin_chip.dart';
import '../widgets/mode_card.dart';
import 'adventure_map_screen.dart';
import 'boss_select_screen.dart';
import 'game_screen.dart';

class ModeSelectScreen extends StatelessWidget {
  const ModeSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.read<GameState>();
    final player = context.watch<PlayerData>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('OYUN MODLARI'),
        actions: const [Padding(padding: EdgeInsets.only(right: 12), child: Center(child: CurrencyBar(showEnergy: false)))],
      ),
      body: Container(
        decoration: AppTheme.backgroundFor(player.selectedTheme),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    ModeCard(
                      mode: GameMode.classic,
                      onTap: () { game.newGame(mode: GameMode.classic); _go(context); },
                    ),
                    const SizedBox(height: 12),
                    ModeCard(
                      mode: GameMode.adventure,
                      tag: '${player.adventureLevel}/200',
                      onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const AdventureMapScreen())),
                    ),
                    const SizedBox(height: 12),
                    ModeCard(
                      mode: GameMode.timeAttack,
                      tag: 'Best ${player.timeAttackBest}',
                      onTap: () {
                        game.setupTimeAttack(GameConstants.timeAttackDuration.inSeconds);
                        _go(context);
                      },
                    ),
                    const SizedBox(height: 12),
                    ModeCard(
                      mode: GameMode.zen,
                      tag: 'Best ${player.zenBest}',
                      onTap: () { game.setupZen(); _go(context); },
                    ),
                    const SizedBox(height: 12),
                    ModeCard(
                      mode: GameMode.daily,
                      tag: 'Bugün',
                      onTap: () {
                        final now = DateTime.now();
                        final seed = now.year * 10000 + now.month * 100 + now.day;
                        game.setupDailyChallenge(seed);
                        _go(context);
                      },
                    ),
                    const SizedBox(height: 12),
                    ModeCard(
                      mode: GameMode.bossBattle,
                      tag: 'Yenilen ${player.bossDefeated}',
                      locked: player.adventureLevel < 5,
                      onTap: () {
                        if (player.adventureLevel < 5) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Boss savaşları için 5. macera bölümüne ulaş.')),
                          );
                          return;
                        }
                        Navigator.push(context, MaterialPageRoute(
                          builder: (_) => const BossSelectScreen(),
                        ));
                      },
                    ),
                  ],
                ),
              ),
              const BannerAdWidget(),
            ],
          ),
        ),
      ),
    );
  }

  void _go(BuildContext context) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const GameScreen()));
  }
}
