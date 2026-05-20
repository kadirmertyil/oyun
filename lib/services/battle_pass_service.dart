import 'package:flutter/foundation.dart';

import '../models/battle_pass.dart';
import '../models/player_data.dart';

/// Battle Pass yardımcı servis — claim, premium aç, tier hesaplama.
class BattlePassService extends ChangeNotifier {
  BattlePassService({required this.playerData});

  final PlayerData playerData;

  int get currentTier => BattlePassCatalog.currentTier(playerData.seasonXp);

  /// Verilen tier'ın free / premium ödülünü claim et.
  Future<bool> claim(int tierIndex, {required bool premium}) async {
    if (tierIndex >= BattlePassCatalog.tiers.length) return false;
    final tier = BattlePassCatalog.tiers[tierIndex];
    final reachedTier = currentTier;
    if (tierIndex >= reachedTier) return false; // tier henüz ulaşılmadı (currentTier completed sayısı)
    final key = '${tierIndex}_${premium ? "p" : "f"}';
    if (playerData.battlePassClaimed.contains(key)) return false;
    if (premium && !playerData.battlePassPremium) return false;

    final reward = premium ? tier.premiumReward : tier.freeReward;
    await _grant(reward);
    await playerData.markBattlePassClaimed(key);
    notifyListeners();
    return true;
  }

  Future<void> unlockPremium({bool fromIap = false, bool fromGems = false}) async {
    if (fromGems) {
      const cost = 800;
      if (playerData.gems < cost) return;
      await playerData.spendGems(cost);
    }
    await playerData.setBattlePassPremium(true);
    notifyListeners();
  }

  /// Ödülü oyuncuya ver (kind'e göre).
  Future<void> _grant(TierReward r) async {
    switch (r.kind) {
      case RewardKind.coins: await playerData.addCoins(r.amount); break;
      case RewardKind.gems: await playerData.addGems(r.amount); break;
      case RewardKind.energy: await playerData.refillEnergy(); break;
      case RewardKind.powerUp:
        if (r.itemId != null) await playerData.addPowerUp(r.itemId!, r.amount);
        break;
      case RewardKind.skin:
        if (r.itemId != null) await playerData.ownSkin(r.itemId!);
        break;
      case RewardKind.theme:
        if (r.itemId != null) await playerData.ownTheme(r.itemId!);
        break;
      case RewardKind.avatar:
        if (r.itemId != null) await playerData.ownAvatar(r.itemId!);
        break;
      case RewardKind.character:
        if (r.itemId != null) await playerData.ownCharacter(r.itemId!);
        break;
      case RewardKind.mystery:
        // Rastgele 100-1000 coin
        final bonus = 100 + (DateTime.now().millisecondsSinceEpoch % 9) * 100;
        await playerData.addCoins(bonus);
        break;
    }
  }

  /// Genel ödül uygulama yardımcısı (Lucky Wheel & Quest dışında).
  Future<void> grantReward(TierReward r) => _grant(r);
}
