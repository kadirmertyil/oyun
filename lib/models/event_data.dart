import 'package:flutter/material.dart';

/// Süreli etkinlikler — özel ödüller ve görseller.
class GameEvent {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final List<Color> gradient;
  final DateTime startsAt;
  final DateTime endsAt;
  final int rewardCoins;
  final int rewardGems;
  final String? rewardSkinId;
  final String? rewardThemeId;

  const GameEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.gradient,
    required this.startsAt,
    required this.endsAt,
    this.rewardCoins = 0,
    this.rewardGems = 0,
    this.rewardSkinId,
    this.rewardThemeId,
  });

  bool isActive(DateTime now) => now.isAfter(startsAt) && now.isBefore(endsAt);
  Duration timeLeft(DateTime now) => endsAt.difference(now);
}

class EventCatalog {
  EventCatalog._();

  /// Her ay yenilenen rotasyon. Şu anki tarihe göre dinamik üretim.
  static List<GameEvent> currentEvents() {
    final now = DateTime.now();
    return [
      GameEvent(
        id: 'weekend_double',
        title: 'Hafta Sonu 2x Coin',
        description: 'Hafta sonu boyunca tüm oyunlardan iki kat coin kazanırsın!',
        icon: Icons.weekend_rounded,
        gradient: const [Color(0xFFFF4D9D), Color(0xFFFFD24A)],
        startsAt: _atWeekday(now, DateTime.saturday),
        endsAt: _atWeekday(now, DateTime.sunday).add(const Duration(days: 1)),
        rewardCoins: 1000, rewardGems: 50,
      ),
      GameEvent(
        id: 'monthly_skin',
        title: 'Aurora Skin Sezonu',
        description: 'Bu ayki özel görev zincirini bitir; Aurora skin\'i kazan.',
        icon: Icons.brush_rounded,
        gradient: const [Color(0xFF7B5CFF), Color(0xFF49E0FF)],
        startsAt: DateTime(now.year, now.month, 1),
        endsAt: DateTime(now.year, now.month + 1, 1),
        rewardSkinId: 'aurora', rewardCoins: 500,
      ),
      GameEvent(
        id: 'boss_marathon',
        title: 'Boss Maratonu',
        description: '5 boss yen, premium tema kazan.',
        icon: Icons.shield_rounded,
        gradient: const [Color(0xFFFF1B6B), Color(0xFF7B2CBF)],
        startsAt: now.subtract(const Duration(days: 1)),
        endsAt: now.add(const Duration(days: 6)),
        rewardThemeId: 'space', rewardGems: 100,
      ),
      GameEvent(
        id: 'lucky_friday',
        title: 'Şanslı Cuma',
        description: 'Cuma günü her saat ücretsiz çevirme!',
        icon: Icons.casino_rounded,
        gradient: const [Color(0xFF35E0A1), Color(0xFF49B8FF)],
        startsAt: _atWeekday(now, DateTime.friday),
        endsAt: _atWeekday(now, DateTime.friday).add(const Duration(days: 1)),
        rewardCoins: 200,
      ),
    ];
  }

  static DateTime _atWeekday(DateTime now, int weekday) {
    final today = DateTime(now.year, now.month, now.day);
    final delta = (weekday - now.weekday) % 7;
    return today.add(Duration(days: delta));
  }
}
