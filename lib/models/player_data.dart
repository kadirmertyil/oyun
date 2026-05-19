import 'package:flutter/foundation.dart';

import '../core/config.dart';
import '../services/storage_service.dart';

/// Kalıcı oyuncu profili: coin, ayarlar, achievement'lar, IAP durumu.
class PlayerData extends ChangeNotifier {
  PlayerData({required this.storage});

  final StorageService storage;

  int _coins = 0;
  int _highScore = 0;
  int _gamesPlayed = 0;
  bool _soundEnabled = true;
  bool _musicEnabled = true;
  bool _hapticEnabled = true;
  bool _removeAdsPurchased = false;
  bool _premiumThemesPurchased = false;
  String _selectedTheme = 'default';
  Set<String> _achievements = <String>{};
  int _dailyStreak = 0;
  int _lastDailyRewardMs = 0;
  int _playStreakDays = 0;
  String _lastPlayDate = '';

  // Getters
  int get coins => _coins;
  int get highScore => _highScore;
  int get gamesPlayed => _gamesPlayed;
  bool get soundEnabled => _soundEnabled;
  bool get musicEnabled => _musicEnabled;
  bool get hapticEnabled => _hapticEnabled;
  bool get removeAdsPurchased => _removeAdsPurchased;
  bool get premiumThemesPurchased => _premiumThemesPurchased;
  String get selectedTheme => _selectedTheme;
  Set<String> get achievements => _achievements;
  int get dailyStreak => _dailyStreak;
  int get lastDailyRewardMs => _lastDailyRewardMs;
  int get playStreakDays => _playStreakDays;
  String get lastPlayDate => _lastPlayDate;

  Future<void> load() async {
    _coins = storage.getInt(StorageService.kCoins, defaultValue: AppConfig.startingCoins);
    _highScore = storage.getInt(StorageService.kHighScore);
    _gamesPlayed = storage.getInt(StorageService.kGamesPlayed);
    _soundEnabled = storage.getBool(StorageService.kSoundEnabled, defaultValue: true);
    _musicEnabled = storage.getBool(StorageService.kMusicEnabled, defaultValue: true);
    _hapticEnabled = storage.getBool(StorageService.kHapticEnabled, defaultValue: true);
    _removeAdsPurchased = storage.getBool(StorageService.kRemoveAds);
    _premiumThemesPurchased = storage.getBool(StorageService.kPremiumThemes);
    _selectedTheme = storage.getString(StorageService.kSelectedTheme, defaultValue: 'default');
    _achievements = storage.getStringList(StorageService.kAchievements).toSet();
    _dailyStreak = storage.getInt(StorageService.kDailyStreak);
    _lastDailyRewardMs = storage.getInt(StorageService.kLastDailyReward);
    _playStreakDays = storage.getInt(StorageService.kPlayStreakDays);
    _lastPlayDate = storage.getString(StorageService.kLastPlayDate);
    notifyListeners();
  }

  // Coin ops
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

  // High score
  Future<void> setHighScore(int score) async {
    if (score > _highScore) {
      _highScore = score;
      await storage.setInt(StorageService.kHighScore, _highScore);
      notifyListeners();
    }
  }

  Future<void> incrementGamesPlayed() async {
    _gamesPlayed++;
    await storage.setInt(StorageService.kGamesPlayed, _gamesPlayed);
    if (_gamesPlayed >= 10) await unlockAchievement('play_10');
    if (_gamesPlayed >= 50) await unlockAchievement('play_50');
    notifyListeners();
  }

  // Settings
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

  // IAP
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

  Future<void> setSelectedTheme(String id) async {
    _selectedTheme = id;
    await storage.setString(StorageService.kSelectedTheme, id);
    notifyListeners();
  }

  // Achievements
  Future<void> unlockAchievement(String id) async {
    if (_achievements.contains(id)) return;
    _achievements.add(id);
    await storage.setStringList(StorageService.kAchievements, _achievements.toList());
    notifyListeners();
  }

  // Daily reward
  /// Kullanıcı bugün ödülü alabilir mi?
  bool canClaimDailyReward() {
    if (_lastDailyRewardMs == 0) return true;
    final last = DateTime.fromMillisecondsSinceEpoch(_lastDailyRewardMs);
    final now = DateTime.now();
    return !(_isSameDay(last, now));
  }

  /// Ödülü al; gün ardışıksa streak +1, kaçırılırsa 1'e döner.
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
        // diff == 0 — zaten aynı gün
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
    // 1.gün 50, 7.gün 500 — geometrik artış
    const base = AppConfig.dailyRewardBaseCoins;
    const max = AppConfig.dailyRewardMaxCoins;
    final t = (day - 1) / 6;
    final v = base + (max - base) * t;
    return v.round();
  }

  // Play streak (oyun başlatma seri)
  Future<void> registerPlay() async {
    final now = DateTime.now();
    final today = '${now.year}-${now.month.toString().padLeft(2,'0')}-${now.day.toString().padLeft(2,'0')}';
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
    await storage.setInt(StorageService.kPlayStreakDays, _playStreakDays);
    await storage.setString(StorageService.kLastPlayDate, _lastPlayDate);
    notifyListeners();
  }

  // Helpers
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
}
