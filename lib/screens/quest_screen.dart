import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../models/player_data.dart';
import '../services/quest_service.dart';
import '../widgets/quest_card.dart';
import '../widgets/section_header.dart';

class QuestScreen extends StatelessWidget {
  const QuestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final qs = context.watch<QuestService>();
    final player = context.watch<PlayerData>();
    final refresh = qs.timeUntilDailyRefresh();
    return Scaffold(
      appBar: AppBar(title: const Text('GÖREVLER')),
      body: Container(
        decoration: AppTheme.backgroundFor(player.selectedTheme),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SectionHeader(
                title: 'Günlük Görevler',
                subtitle: 'Yenilenme: ${refresh.inHours}sa ${refresh.inMinutes % 60}dk',
              ),
              ...qs.daily.map((q) => QuestCard(
                quest: q, onClaim: () => qs.claim(q))),
              const SizedBox(height: 16),
              const SectionHeader(title: 'Haftalık Görevler'),
              ...qs.weekly.map((q) => QuestCard(
                quest: q, onClaim: () => qs.claim(q))),
            ],
          ),
        ),
      ),
    );
  }
}
