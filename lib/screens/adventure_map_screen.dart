import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../models/game_state.dart';
import '../models/level_data.dart';
import '../models/player_data.dart';
import '../widgets/level_tile.dart';
import 'game_screen.dart';

class AdventureMapScreen extends StatelessWidget {
  const AdventureMapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerData>();
    final currentLevel = player.adventureLevel;
    return Scaffold(
      appBar: AppBar(title: Text('MACERA • Bölüm ${((currentLevel - 1) ~/ 20) + 1}')),
      body: Container(
        decoration: AppTheme.backgroundFor(player.selectedTheme),
        child: SafeArea(
          child: GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 5, mainAxisSpacing: 10, crossAxisSpacing: 10),
            itemCount: LevelCatalog.totalLevels(),
            itemBuilder: (ctx, i) {
              final level = LevelCatalog.all[i];
              final stars = player.adventureStars[level.id] ?? 0;
              final locked = level.id > currentLevel;
              final current = level.id == currentLevel;
              return LevelTile(
                level: level,
                stars: stars,
                locked: locked,
                current: current,
                onTap: () {
                  final game = context.read<GameState>();
                  LevelGoalLite goalLite;
                  switch (level.goal) {
                    case LevelGoal.reachScore: goalLite = LevelGoalLite.scoreTarget; break;
                    case LevelGoal.clearLines: goalLite = LevelGoalLite.linesTarget; break;
                    case LevelGoal.placeBlocks: goalLite = LevelGoalLite.placeTarget; break;
                    case LevelGoal.comboTarget: goalLite = LevelGoalLite.comboTarget; break;
                    case LevelGoal.surviveBlocks: goalLite = LevelGoalLite.surviveTarget; break;
                  }
                  game.setupAdventure(
                    levelId: level.id,
                    target: level.target,
                    goal: goalLite,
                    movesLimit: level.movesLimit,
                    timeLimit: level.timeLimitSec,
                  );
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const GameScreen()));
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
