import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../models/event_data.dart';
import '../models/player_data.dart';

class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerData>();
    final events = EventCatalog.currentEvents();
    final now = DateTime.now();
    return Scaffold(
      appBar: AppBar(title: const Text('ETKİNLİKLER')),
      body: Container(
        decoration: AppTheme.backgroundFor(player.selectedTheme),
        child: SafeArea(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: events.length,
            itemBuilder: (ctx, i) {
              final e = events[i];
              final active = e.isActive(now);
              final left = e.timeLeft(now);
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: e.gradient),
                  borderRadius: BorderRadius.circular(20),
                  border: active
                    ? Border.all(color: AppColors.gold, width: 2) : null,
                  boxShadow: active ? [BoxShadow(
                    color: e.gradient.first.withOpacity(0.4),
                    blurRadius: 18, offset: const Offset(0, 6))] : null,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Icon(e.icon, color: Colors.white, size: 32),
                      const SizedBox(width: 10),
                      Expanded(child: Text(e.title, style: const TextStyle(
                        color: Colors.white, fontSize: 18,
                        fontWeight: FontWeight.w900))),
                      if (active)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.success,
                            borderRadius: BorderRadius.circular(8)),
                          child: const Text('AKTİF', style: TextStyle(
                            color: Colors.white, fontSize: 10,
                            fontWeight: FontWeight.w900)),
                        ),
                    ]),
                    const SizedBox(height: 8),
                    Text(e.description, style: const TextStyle(
                      color: Colors.white70, fontSize: 13)),
                    const SizedBox(height: 8),
                    if (active)
                      Text('Bitis: ${left.inDays}g ${left.inHours % 24}sa',
                        style: const TextStyle(color: Colors.white60,
                          fontSize: 11, fontWeight: FontWeight.w700))
                    else
                      const Text('Henüz başlamadı',
                        style: TextStyle(color: Colors.white38, fontSize: 11)),
                    const SizedBox(height: 6),
                    Row(children: [
                      if (e.rewardCoins > 0) ...[
                        const Icon(Icons.monetization_on, color: AppColors.gold, size: 14),
                        const SizedBox(width: 2),
                        Text('${e.rewardCoins}', style: const TextStyle(
                          color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                        const SizedBox(width: 8),
                      ],
                      if (e.rewardGems > 0) ...[
                        const Icon(Icons.diamond_rounded, color: AppColors.gem, size: 14),
                        const SizedBox(width: 2),
                        Text('${e.rewardGems}', style: const TextStyle(
                          color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                      ],
                    ]),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
