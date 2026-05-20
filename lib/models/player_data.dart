import 'dart:convert';
import 'package:flutter/foundation.dart';

import '../core/config.dart';
import '../services/storage_service.dart';

/// Kalıcı oyuncu profili: tüm ekonomi, ayarlar, achievement, IAP, koleksiyon.
class PlayerData extends ChangeNotifier {
  PlayerData({required this.storage});

  final StorageService storage;

  // ----- Para birimleri / ekonomi
  int _coins = 0;
  int _gems = 0;
  int _energy = 0;
  int _lastEnergyMs = 0;

  // ----- Stat
  int _highScore = 0;
  int _gamesPlayed = 0;
  int _totalScoreEver = 0;
  int _totalLinesCleared = 0;
  int _totalCellsPlaced = 0;

  // ----- XP / level
  int _xp = 0;
  int _level = 1;
  int _seasonXp = 0;
  int _seasonId = 1;
  bool _bpPremium = false;
  Set<String> _bpClaimed = <String>{};

  // ----- Settings
  bool _soundEnabled = true;
  bool _musicEnabled = true;
  bool _hapticEnabled = true;
  bool _notifEnabled = true;
  String _locale = 'tr';

  // ----- Cosmetics & koleksiyon
  String _selectedTheme = 'default';
  String _selectedSkin = 'default';
  String _selectedAvatar = 'avatar_default';
  String _selectedCharacter = 'char_default';
  String _playerName = 'Oyuncu';
  Set<String> _ownedSkins = <String>{'default'};
  Set<String> _ownedThemes = <String>{'default'};
  Set<String> _ownedAvatars = <String>{'avatar_default'};
  Set<String> _ownedCharacters = <String>{'char_default'};

  // ----- IAP
  bool _removeAdsPurchased = false;
  bool _premiumThemesPurchased = false;
  bool _vipMember = false;
  int _vipExpiryMs = 0;

  // ----- Daily / streak
  Set<String> _achievements = <String>{};
  int _dailyStreak = 0;
  int _lastDailyRewardMs = 0;
  int _playStreakDays = 0;
  String _lastPlayDate = '';

  // ----- Inventory (power-up sayıları)
  final Map<String, int> _inv = {};

  // ----- Adventure
  int _adventureLevel = 1;
  Map<int, int> _adventureStars = {}; // levelId -> 0-3

  // ----- Mode high scores
  int _timeAttackBest = 0;
  int _zenBest = 0;
  int _bossDefeated = 0;
  int _dailyChallengeBest = 0;
  String _dailyChallengeDate = '';

  // ----- Lucky wheel
  int _wheelLastSpinMs = 0;
  int _wheelAdSpinsToday = 0;
  String _wheelAdSpinDate = '';

  // ----- Quests
  int _questsCompletedTotal = 0;

  // ====== Getters ======
  int get coins => _coins;
  int get gems => _gems;
  int get energy => _energy;
  int get maxEnergy => AppConfig.maxEnergy;
  int get lastEnergyMs => _lastEnergyMs;
  int get highScore => _highScore;
  int get gamesPlayed => _gamesPlayed;
  int get totalScoreEver => _totalScoreEver;
  int get totalLinesCleared => _totalLinesCleared;
  int get totalCellsPlaced => _totalCellsPlaced;

  int get xp => _xp;
  int get level => _level;
  int get xpForNextLevel => xpRequiredForLevel(_level + 1);
  int get xpProgressInLevel => _xp - xpRequiredForLevel(_level);
  int get xpSpanForLevel => xpRequiredForLevel(_level + 1) - xpRequiredForLevel(_level);
  int get seasonXp => _seasonXp;
  int get seasonId => _seasonId;
  bool get battlePassPremium => _bpPremium;
  Set<String> get battlePassClaimed => _bpClaimed;

  bool get soundEnabled => _soundEnabled;
  bool get musicEnabled => _musicEnabled;
  bool get hapticEnabled => _hapticEnabled;
  bool get notifEnabled => _notifEnabled;
  String get locale => _locale;

  String get selectedTheme => _selectedTheme;
  String get selectedSkin => _selectedSkin;
  String get selectedAvatar => _selectedAvatar;
  String get selectedCharacter => _selectedCharacter;
  String get playerName => _playerName;
  Set<String> get ownedSkins => _ownedSkins;
  Set<String> get ownedThemes => _ownedThemes;
  Set<String> get ownedAvatars => _ownedAvatars;
  Set<String> get ownedCharacters => _ownedCharacters;

  bool get removeAdsPurchased => _removeAdsPurchased;
  bool get premiumThemesPurchased => _premiumThemesPurchased;
  bool get vipMember => _vipMember && DateTime.now().millisecondsSinceEpoch < _vipExpiryMs;
  int get vipExpiryMs => _vipExpiryMs;

  Set<String> get achievements => _achievements;
  int get dailyStreak => _dailyStreak;
  int get lastDailyRewardMs => _lastDailyRewardMs;
  int get playStreakDays => _playStreakDays;
  String get lastPlayDate => _lastPlayDate;

  Map<String, int> get inventory => Map.unmodifiable(_inv);
  int powerUpCount(String id) => _inv[id] ?? 0;

  int get adventureLevel => _adventureLevel;
  Map<int, int> get adventureStars => _adventureStars;
  int get adventureTotalStars =>
      _adventureStars.values.fold(0, (a, b) => a + b);

  int get timeAttackBest => _timeAttackBest;
  int get zenBest => _zenBest;
  int get bossDefeated => _bossDefeated;
  int get dailyChallengeBest => _dailyChallengeBest;
  String get dailyChallengeDate => _dailyChallengeDate;

  int get wheelLastSpinMs => _wheelLastSpinMs;
  int get wheelAdSpinsToday => _wheelAdSpinsToday;
  String get wheelAdSpinDate => _wheelAdSpinDate;
  int get questsCompletedTotal => _questsCompletedTotal;

  // ====== Load ======
  Future<void> load() async {
    _coins = storage.getInt(StorageService.kCoins, defaultValue: AppConfig.startingCoins);
    _gems = storage.getInt(StorageService.kGems, defaultValue: AppConfig.startingGems);
    _energy = storage.getInt(StorageService.kEnergy, defaultValue: AppConfig.startingEnergy);
    _lastEnergyMs = storage.getInt(StorageService.kLastEnergyMs);

    _highScore = storage.getInt(StorageService.kHighScore);
    _gamesPlayed = storage.getInt(StorageService.kGamesPlayed);
    _totalScoreEver = storage.getInt(StorageService.kTotalScoreEver);
    _totalLinesCleared = storage.getInt(StorageService.kTotalLinesCleared);
    _totalCellsPlaced = storage.getInt(StorageService.kTotalCellsPlaced);

    _xp = storage.getInt(StorageService.kPlayerXp);
    _level = storage.getInt(StorageService.kPlayerLevel, defaultValue: 1);
    _seasonXp = storage.getInt(StorageService.kSeasonXp);
    _seasonId = storage.getInt(StorageService.kSeasonId, defaultValue: 1);
    _bpPremium = storage.getBool(StorageService.kBattlePassPremium);
    _bpClaimed = storage.getStringList(StorageService.kBattlePassClaimed).toSet();

    _soundEnabled = storage.getBool(StorageService.kSoundEnabled, defaultValue: true);
    _musicEnabled = storage.getBool(StorageService.kMusicEnabled, defaultValue: true);
    _hapticEnabled = storage.getBool(StorageService.kHapticEnabled, defaultValue: true);
    _notifEnabled = storage.getBool(StorageService.kNotifEnabled, defaultValue: true);
    _locale = storage.getString(StorageService.kLocale, defaultValue: 'tr');

    _selectedTheme = storage.getString(StorageService.kSelectedTheme, defaultValue: 'default');
    _selectedSkin = storage.getString(StorageService.kSelectedSkin, defaultValue: 'default');
    _selectedAvatar = storage.getString(StorageService.kSelectedAvatar, defaultValue: 'avatar_default');
    _selectedCharacter = storage.getString(StorageService.kSelectedCharacter, defaultValue: 'char_default');
    _playerName = storage.getString(StorageService.kPlayerName, defaultValue: 'Oyuncu');

    _ownedSkins = storage.getStringList(StorageService.kOwnedSkins).toSet()..add('default');
    _ownedThemes = storage.getStringList(StorageService.kOwnedThemes).toSet()..add('default');
    _ownedAvatars = storage.getStringList(StorageService.kOwnedAvatars).toSet()..add('avatar_default');
    _ownedCharacters = storage.getStringList(StorageService.kOwnedCharacters).toSet()..add('char_default');

    _removeAdsPurchased = storage.getBool(StorageService.kRemoveAds);
    _premiumThemesPurchased = storage.getBool(StorageService.kPremiumThemes);
    _vipMember = storage.getBool(StorageService.kVipMember);
    _vipExpiryMs = storage.getInt(StorageService.kVipExpiryMs);

    _achievements = storage.getStringList(StorageService.kAchievements).toSet();
    _dailyStreak = storage.getInt(StorageService.kDailyStreak);
    _lastDailyRewardMs = storage.getInt(StorageService.kLastDailyReward);
    _playStreakDays = storage.getInt(StorageService.kPlayStreakDays);
    _lastPlayDate = storage.getString(StorageService.kLastPlayDate);

    // Inventory
    _inv['bomb'] = storage.getInt(StorageService.kInvBomb, defaultValue: 1);
    _inv['lineClear'] = storage.getInt(StorageService.kInvLine, defaultValue: 1);
    _inv['shuffle'] = storage.getInt(StorageService.kInvShuffle, defaultValue: 1);
    _inv['undo'] = storage.getInt(StorageService.kInvUndo, defaultValue: 1);
    _inv['hammer'] = storage.getInt(StorageService.kInvHammer);
    _inv['swap'] = storage.getInt(StorageService.kInvSwap);
    _inv['freeze'] = storage.getInt(StorageService.kInvFreeze);
    _inv['rainbow'] = storage.getInt(StorageService.kInvRainbow);
    _inv['magnet'] = storage.getInt(StorageService.kInvMagnet);

    _adventureLevel = storage.getInt(StorageService.kAdventureLevel, defaultValue: 1);
    final starsRaw = storage.getString(StorageService.kAdventureStars);
    _adventureStars = _decodeStars(starsRaw);

    _timeAttackBest = storage.getInt(StorageService.kTimeAttackBest);
    _zenBest = storage.getInt(StorageService.kZenBest);
    _bossDefeated = storage.getInt(StorageService.kBossDefeated);
    _dailyChallengeBest = storage.getInt(StorageService.kDailyChallengeBest);
    _dailyChallengeDate = storage.getString(StorageService.kDailyChallengeDate);

    _wheelLastSpinMs = storage.getInt(StorageService.kWheelLastSpinMs);
    _wheelAdSpinsToday = storage.getInt(StorageService.kWheelAdSpinsToday);
    _wheelAdSpinDate = storage.getString(StorageService.kWheelAdSpinDate);

    _questsCompletedTotal = storage.getInt(StorageService.kQuestsCompletedTotal);

    // İlk açılışta token bas
    if (storage.getInt(StorageService.kFirstLaunchMs) == 0) {
      await storage.setInt(StorageService.kFirstLaunchMs, DateTime.now().millisecondsSinceEpoch);
    }
    notifyListeners();
  }

  // ====== XP ve seviye ======
  /// Klasik artan eğri: 100, 250, 450, 700, ... 100 + 150*(n-1) + 50*(n-1)^2/2
  int xpRequiredForLevel(int lvl) {
    if (lvl <= 1) return 0;
    final n = lvl - 1;
    return 100 * n + (25 * n * (n - 1));
  }

  Future<void> addXp(int amount) async {
    if (amount <= 0) return;
    _xp += amount;
    int leveled = 0;
    while (_xp >= xpRequiredForLevel(_level + 1)) {
      _level += 1;
      leveled += 1;
    }
    if (leveled > 0) {
      // Level-up bonus
      await addCoins(leveled * 50);
      await addGems(leveled);
      if (_level >= 10) await unlockAchievement('profile_lvl_10');
      if (_level >= 25) await unlockAchievement('profile_lvl_25');
      if (_level >= 50) await unlockAchievement('profile_lvl_50');
      if (_level >= 100) await unlockAchievement('profile_lvl_100');
    }
    await storage.setInt(StorageService.kPlayerXp, _xp);
    await storage.setInt(StorageService.kPlayerLevel, _level);
    notifyListeners();
  }

  // Season XP
  Future<void> addSeasonXp(int amount) async {
    if (amount <= 0) return;
    _seasonXp += amount;
    await storage.setInt(StorageService.kSeasonXp, _seasonXp);
    notifyListeners();
  }

  Future<void> resetSeason(int newSeasonId) async {
    _seasonXp = 0;
    _seasonId = newSeasonId;
    _bpPremium = false;
    _bpClaimed = <String>{};
    await storage.setInt(StorageService.kSeasonXp, 0);
    await storage.setInt(StorageService.kSeasonId, newSeasonId);
    await storage.setBool(StorageService.kBattlePassPremium, false);
    await storage.setStringList(StorageService.kBattlePassClaimed, []);
    notifyListeners();
  }

  Future<void> setBattlePassPremium(bool v) async {
    _bpPremium = v;
    await storage.setBool(StorageService.kBattlePassPremium, v);
    notifyListeners();
  }

  Future<void> markBattlePassClaimed(String key) async {
    _bpClaimed.add(key);
    await storage.setStringList(StorageService.kBattlePassClaimed, _bpClaimed.toList());
    notifyListeners();
  }

  // ====== Para birimleri ======
  Future<void> addCoins(int amount) async {
    if (amount <= 0) return;
    _coins += amount;
    await storage.setInt(StorageService.kCoins, _coins);
    notifyListeners();
  }

  Future<bool> spendCoins(int amount) async {
    if (_coins < amount) return false;
    _coins -= amount;
    await storage.setInt(StorageService.kCoins, _coins);
    notifyListeners();
    return true;
  }

  Future<void> addGems(int amount) async {
    if (amount <= 0) return;
    _gems += amount;
    await storage.setInt(StorageService.kGems, _gems);
    notifyListeners();
  }

  Future<bool> spendGems(int amount) async {
    if (_gems < amount) return false;
    _gems -= amount;
    await storage.setInt(StorageService.kGems, _gems);
    notifyListeners();
    return true;
  }

  // ====== Energy regen ======
  /// Enerji yenileme zamanı geldi mi kontrol eder ve ekler.
  void tickEnergy() {
    if (_energy >= AppConfig.maxEnergy) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    final elapsed = now - _lastEnergyMs;
    final perTick = AppConfig.energyRechargeTime.inMilliseconds;
    if (perTick <= 0) return;
    final ticks = elapsed ~/ perTick;
    if (ticks > 0) {
      _energy = (_energy + ticks).clamp(0, AppConfig.maxEnergy);
      _lastEnergyMs = now - (elapsed % perTick);
      storage.setInt(StorageService.kEnergy, _energy);
      storage.setInt(StorageService.kLastEnergyMs, _lastEnergyMs);
      notifyListeners();
    }
  }

  Duration timeUntilNextEnergy() {
    if (_energy >= AppConfig.maxEnergy) return Duration.zero;
    final now = DateTime.now().millisecondsSinceEpoch;
    final elapsed = now - _lastEnergyMs;
    final perTick = AppConfig.energyRechargeTime.inMilliseconds;
    final remain = perTick - (elapsed % perTick);
    return Duration(milliseconds: remain);
  }

  Future<bool> consumeEnergy([int amount = 1]) async {
    tickEnergy();
    if (_energy < amount) return false;
    _energy -= amount;
    if (_lastEnergyMs == 0 || _energy + amount == AppConfig.maxEnergy) {
      _lastEnergyMs = DateTime.now().millisecondsSinceEpoch;
    }
    await storage.setInt(StorageService.kEnergy, _energy);
    await storage.setInt(StorageService.kLastEnergyMs, _lastEnergyMs);
    notifyListeners();
    return true;
  }

  Future<void> refillEnergy() async {
    _energy = AppConfig.maxEnergy;
    await storage.setInt(StorageService.kEnergy, _energy);
    notifyListeners();
  }

  // ====== High score & oyun istatistikleri ======
  Future<void> setHighScore(int score) async {
    _totalScoreEver += score;
    await storage.setInt(StorageService.kTotalScoreEver, _totalScoreEver);
    if (score > _highScore) {
      _highScore = score;
      await storage.setInt(StorageService.kHighScore, _highScore);
    }
    notifyListeners();
  }

  Future<void> incrementGamesPlayed() async {
    _gamesPlayed++;
    await storage.setInt(StorageService.kGamesPlayed, _gamesPlayed);
    if (_gamesPlayed >= 10) await unlockAchievement('play_10');
    if (_gamesPlayed >= 50) await unlockAchievement('play_50');
    if (_gamesPlayed >= 100) await unlockAchievement('play_100');
    if (_gamesPlayed >= 500) await unlockAchievement('play_500');
    notifyListeners();
  }

  Future<void> addLinesCleared(int n) async {
    _totalLinesCleared += n;
    await storage.setInt(StorageService.kTotalLinesCleared, _totalLinesCleared);
    notifyListeners();
  }

  Future<void> addCellsPlaced(int n) async {
    _totalCellsPlaced += n;
    await storage.setInt(StorageService.kTotalCellsPlaced, _totalCellsPlaced);
    notifyListeners();
  }

  Future<void> setTimeAttackBest(int v) async {
    if (v > _timeAttackBest) {
      _timeAttackBest = v;
      await storage.setInt(StorageService.kTimeAttackBest, v);
      notifyListeners();
    }
  }

  Future<void> setZenBest(int v) async {
    if (v > _zenBest) {
      _zenBest = v;
      await storage.setInt(StorageService.kZenBest, v);
      notifyListeners();
    }
  }

  Future<void> setDailyChallengeBest(int score, String date) async {
    if (date != _dailyChallengeDate) {
      _dailyChallengeDate = date;
      _dailyChallengeBest = score;
      await storage.setString(StorageService.kDailyChallengeDate, date);
      await storage.setInt(StorageService.kDailyChallengeBest, score);
      notifyListeners();
    } else if (score > _dailyChallengeBest) {
      _dailyChallengeBest = score;
      await storage.setInt(StorageService.kDailyChallengeBest, score);
      notifyListeners();
    }
  }

  Future<void> incrementBossDefeated() async {
    _bossDefeated += 1;
    await storage.setInt(StorageService.kBossDefeated, _bossDefeated);
    if (_bossDefeated == 1) await unlockAchievement('boss_first');
    if (_bossDefeated >= 10) await unlockAchievement('boss_10');
    notifyListeners();
  }

  // ====== Adventure ======
  Future<void> setAdventureProgress(int levelId, int stars) async {
    final current = _adventureStars[levelId] ?? 0;
    if (stars > current) {
      _adventureStars[levelId] = stars;
      await storage.setString(StorageService.kAdventureStars, _encodeStars());
    }
    if (levelId >= _adventureLevel) {
      _adventureLevel = (levelId + 1).clamp(1, 200);
      await storage.setInt(StorageService.kAdventureLevel, _adventureLevel);
    }
    if (levelId == 1) await unlockAchievement('adventure_first_clear');
    if (_adventureStars.length >= 50) await unlockAchievement('adventure_50');
    if (_adventureStars.length >= 100) await unlockAchievement('adventure_100');
    if (_adventureStars.length >= 200) await unlockAchievement('adventure_all');
    notifyListeners();
  }

  String _encodeStars() {
    final entries = _adventureStars.entries.map((e) => '${e.key}:${e.value}').toList();
    return entries.join(',');
  }

  Map<int, int> _decodeStars(String s) {
    final m = <int, int>{};
    if (s.isEmpty) return m;
    for (final pair in s.split(',')) {
      final p = pair.split(':');
      if (p.length == 2) {
        final k = int.tryParse(p[0]);
        final v = int.tryParse(p[1]);
        if (k != null && v != null) m[k] = v;
      }
    }
    return m;
  }

  // ====== Settings ======
  Future<void> setSoundEnabled(bool v) async {
    _soundEnabled = v;
    await storage.setBool(StorageService.kSoundEnabled, v);
    notifyListeners();
  }

  Future<void> setMusicEnabled(bool v) async {
    _musicEnabled = v;
    await storage.setBool(StorageService.kMusicEnabled, v);
    notifyListeners();
  }

  Future<void> setHapticEnabled(bool v) async {
    _hapticEnabled = v;
    await storage.setBool(StorageService.kHapticEnabled, v);
    notifyListeners();
  }

  Future<void> setNotifEnabled(bool v) async {
    _notifEnabled = v;
    await storage.setBool(StorageService.kNotifEnabled, v);
    notifyListeners();
  }

  Future<void> setLocale(String l) async {
    _locale = l;
    await storage.setString(StorageService.kLocale, l);
    notifyListeners();
  }

  Future<void> setPlayerName(String n) async {
    _playerName = n.trim().isEmpty ? 'Oyuncu' : n.trim();
    await storage.setString(StorageService.kPlayerName, _playerName);
    notifyListeners();
  }

  // ====== IAP & cosmetics ======
  Future<void> setRemoveAdsPurchased(bool v) async {
    _removeAdsPurchased = v;
    await storage.setBool(StorageService.kRemoveAds, v);
    notifyListeners();
  }

  Future<void> setPremiumThemesPurchased(bool v) async {
    _premiumThemesPurchased = v;
    await storage.setBool(StorageService.kPremiumThemes, v);
    notifyListeners();
  }

  Future<void> setVipMember(bool v, {int days = 30}) async {
    _vipMember = v;
    if (v) {
      _vipExpiryMs = DateTime.now().add(Duration(days: days)).millisecondsSinceEpoch;
    } else {
      _vipExpiryMs = 0;
    }
    await storage.setBool(StorageService.kVipMember, v);
    await storage.setInt(StorageService.kVipExpiryMs, _vipExpiryMs);
    notifyListeners();
  }

  Future<void> setSelectedTheme(String id) async {
    _selectedTheme = id;
    await storage.setString(StorageService.kSelectedTheme, id);
    notifyListeners();
  }

  Future<void> setSelectedSkin(String id) async {
    _selectedSkin = id;
    await storage.setString(StorageService.kSelectedSkin, id);
    notifyListeners();
  }

  Future<void> setSelectedAvatar(String id) async {
    _selectedAvatar = id;
    await storage.setString(StorageService.kSelectedAvatar, id);
    notifyListeners();
  }

  Future<void> setSelectedCharacter(String id) async {
    _selectedCharacter = id;
    await storage.setString(StorageService.kSelectedCharacter, id);
    notifyListeners();
  }

  Future<void> ownSkin(String id) async {
    _ownedSkins.add(id);
    await storage.setStringList(StorageService.kOwnedSkins, _ownedSkins.toList());
    notifyListeners();
  }

  Future<void> ownTheme(String id) async {
    _ownedThemes.add(id);
    await storage.setStringList(StorageService.kOwnedThemes, _ownedThemes.toList());
    notifyListeners();
  }

  Future<void> ownAvatar(String id) async {
    _ownedAvatars.add(id);
    await storage.setStringList(StorageService.kOwnedAvatars, _ownedAvatars.toList());
    notifyListeners();
  }

  Future<void> ownCharacter(String id) async {
    _ownedCharacters.add(id);
    await storage.setStringList(StorageService.kOwnedCharacters, _ownedCharacters.toList());
    notifyListeners();
  }

  // ====== Achievements ======
  Future<void> unlockAchievement(String id) async {
    if (_achievements.contains(id)) return;
    _achievements.add(id);
    await storage.setStringList(StorageService.kAchievements, _achievements.toList());
    // Achievement ödülü
    await addCoins(50);
    await addGems(2);
    notifyListeners();
  }

  // ====== Inventory (power-up sayıları) ======
  Future<void> addPowerUp(String id, int count) async {
    final cur = _inv[id] ?? 0;
    _inv[id] = cur + count;
    await _persistInv(id);
    notifyListeners();
  }

  Future<bool> consumePowerUp(String id) async {
    final cur = _inv[id] ?? 0;
    if (cur <= 0) return false;
    _inv[id] = cur - 1;
    await _persistInv(id);
    notifyListeners();
    return true;
  }

  Future<void> _persistInv(String id) async {
    final v = _inv[id] ?? 0;
    switch (id) {
      case 'bomb': await storage.setInt(StorageService.kInvBomb, v); break;
      case 'lineClear': await storage.setInt(StorageService.kInvLine, v); break;
      case 'shuffle': await storage.setInt(StorageService.kInvShuffle, v); break;
      case 'undo': await storage.setInt(StorageService.kInvUndo, v); break;
      case 'hammer': await storage.setInt(StorageService.kInvHammer, v); break;
      case 'swap': await storage.setInt(StorageService.kInvSwap, v); break;
      case 'freeze': await storage.setInt(StorageService.kInvFreeze, v); break;
      case 'rainbow': await storage.setInt(StorageService.kInvRainbow, v); break;
      case 'magnet': await storage.setInt(StorageService.kInvMagnet, v); break;
    }
  }

  // ====== Lucky Wheel ======
  Future<void> markWheelSpin() async {
    _wheelLastSpinMs = DateTime.now().millisecondsSinceEpoch;
    await storage.setInt(StorageService.kWheelLastSpinMs, _wheelLastSpinMs);
    notifyListeners();
  }

  bool canFreeSpin() {
    if (_wheelLastSpinMs == 0) return true;
    final last = DateTime.fromMillisecondsSinceEpoch(_wheelLastSpinMs);
    return !_isSameDay(last, DateTime.now());
  }

  Future<void> addAdSpinUsedToday() async {
    final today = _todayStr();
    if (_wheelAdSpinDate != today) {
      _wheelAdSpinDate = today;
      _wheelAdSpinsToday = 0;
    }
    _wheelAdSpinsToday += 1;
    await storage.setString(StorageService.kWheelAdSpinDate, _wheelAdSpinDate);
    await storage.setInt(StorageService.kWheelAdSpinsToday, _wheelAdSpinsToday);
    notifyListeners();
  }

  int adSpinsRemaining(int dailyMax) {
    final today = _todayStr();
    if (_wheelAdSpinDate != today) return dailyMax;
    return (dailyMax - _wheelAdSpinsToday).clamp(0, dailyMax);
  }

  // ====== Daily reward ======
  bool canClaimDailyReward() {
    if (_lastDailyRewardMs == 0) return true;
    final last = DateTime.fromMillisecondsSinceEpoch(_lastDailyRewardMs);
    final now = DateTime.now();
    return !(_isSameDay(last, now));
  }

  Future<int> claimDailyReward() async {
    final now = DateTime.now();
    if (_lastDailyRewardMs == 0) {
      _dailyStreak = 1;
    } else {
      final last = DateTime.fromMillisecondsSinceEpoch(_lastDailyRewardMs);
      final diff = _dayDiff(last, now);
      if (diff == 1) {
        _dailyStreak = (_dailyStreak + 1).clamp(1, 7);
      } else if (diff > 1) {
        _dailyStreak = 1;
      } else {
        return 0;
      }
    }
    _lastDailyRewardMs = now.millisecondsSinceEpoch;
    await storage.setInt(StorageService.kDailyStreak, _dailyStreak);
    await storage.setInt(StorageService.kLastDailyReward, _lastDailyRewardMs);

    final reward = _dailyRewardForDay(_dailyStreak);
    await addCoins(reward);
    if (_dailyStreak >= 3) await unlockAchievement('streak_3');
    if (_dailyStreak >= 7) await unlockAchievement('streak_7');
    notifyListeners();
    return reward;
  }

  int dailyRewardForDay(int day) => _dailyRewardForDay(day);

  int _dailyRewardForDay(int day) {
    const base = AppConfig.dailyRewardBaseCoins;
    const max = AppConfig.dailyRewardMaxCoins;
    final t = (day - 1) / 6;
    final v = base + (max - base) * t;
    return v.round();
  }

  // ====== Play streak ======
  Future<void> registerPlay() async {
    final now = DateTime.now();
    final today = _todayStr();
    if (_lastPlayDate.isEmpty) {
      _playStreakDays = 1;
    } else if (_lastPlayDate != today) {
      final last = _parseDate(_lastPlayDate);
      if (last != null && _dayDiff(last, now) == 1) {
        _playStreakDays += 1;
      } else if (last == null || _dayDiff(last, now) > 1) {
        _playStreakDays = 1;
      }
    }
    _lastPlayDate = today;
    if (_playStreakDays >= 14) await unlockAchievement('streak_14');
    if (_playStreakDays >= 30) await unlockAchievement('streak_30');
    await storage.setInt(StorageService.kPlayStreakDays, _playStreakDays);
    await storage.setString(StorageService.kLastPlayDate, _lastPlayDate);
    notifyListeners();
  }

  Future<void> incrementQuestCompleted() async {
    _questsCompletedTotal += 1;
    await storage.setInt(StorageService.kQuestsCompletedTotal, _questsCompletedTotal);
    if (_questsCompletedTotal >= 100) await unlockAchievement('quest_100');
    notifyListeners();
  }

  // ====== Helpers ======
  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  int _dayDiff(DateTime a, DateTime b) {
    final da = DateTime(a.year, a.month, a.day);
    final db = DateTime(b.year, b.month, b.day);
    return db.difference(da).inDays;
  }

  DateTime? _parseDate(String iso) {
    try {
      final parts = iso.split('-');
      return DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
    } catch (_) { return null; }
  }

  String _todayStr() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2,'0')}-${now.day.toString().padLeft(2,'0')}';
  }

  /// JSON profil çıktısı (paylaşma vs.)
  Map<String, dynamic> toExport() => {
    'name': _playerName,
    'level': _level,
    'xp': _xp,
    'highScore': _highScore,
    'gamesPlayed': _gamesPlayed,
    'totalLinesCleared': _totalLinesCleared,
    'achievements': _achievements.length,
    'adventureLevel': _adventureLevel,
    'adventureStars': adventureTotalStars,
    'season': _seasonId,
  };

  String exportJson() => jsonEncode(toExport());
}
