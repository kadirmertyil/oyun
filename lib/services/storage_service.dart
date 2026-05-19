import 'package:shared_preferences/shared_preferences.dart';

/// Tüm yerel kalıcı veri burada okunur/yazılır.
class StorageService {
  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ---- Generic
  Future<bool> setInt(String k, int v) => _prefs.setInt(k, v);
  int getInt(String k, {int defaultValue = 0}) => _prefs.getInt(k) ?? defaultValue;

  Future<bool> setBool(String k, bool v) => _prefs.setBool(k, v);
  bool getBool(String k, {bool defaultValue = false}) => _prefs.getBool(k) ?? defaultValue;

  Future<bool> setString(String k, String v) => _prefs.setString(k, v);
  String getString(String k, {String defaultValue = ''}) => _prefs.getString(k) ?? defaultValue;

  Future<bool> setStringList(String k, List<String> v) => _prefs.setStringList(k, v);
  List<String> getStringList(String k) => _prefs.getStringList(k) ?? <String>[];

  Future<bool> remove(String k) => _prefs.remove(k);

  // ---- Anahtarlar
  static const kCoins = 'coins';
  static const kHighScore = 'high_score';
  static const kSoundEnabled = 'sound_on';
  static const kMusicEnabled = 'music_on';
  static const kHapticEnabled = 'haptic_on';
  static const kRemoveAds = 'remove_ads';
  static const kPremiumThemes = 'premium_themes';
  static const kSelectedTheme = 'selected_theme';
  static const kAchievements = 'achievements';
  static const kGamesPlayed = 'games_played';
  static const kLastDailyReward = 'last_daily_reward';      // millisecondsSinceEpoch
  static const kDailyStreak = 'daily_streak';               // ardışık gün sayısı
  static const kAdSessionCount = 'ad_session_count';
  static const kPlayStreakDays = 'play_streak_days';
  static const kLastPlayDate = 'last_play_date';            // YYYY-MM-DD
  static const kRevivedThisGame = 'revived_this_game';
  // Oyun durumu kalıcı kaydı
  static const kSavedBoard = 'saved_board';
  static const kSavedTray = 'saved_tray';
  static const kSavedScore = 'saved_score';
  static const kSavedCombo = 'saved_combo';
  static const kHasSavedGame = 'has_saved_game';
}
