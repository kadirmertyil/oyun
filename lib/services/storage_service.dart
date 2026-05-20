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

  Future<bool> setDouble(String k, double v) => _prefs.setDouble(k, v);
  double getDouble(String k, {double defaultValue = 0}) => _prefs.getDouble(k) ?? defaultValue;

  Future<bool> remove(String k) => _prefs.remove(k);

  Future<bool> clearAll() => _prefs.clear();

  // ---- Anahtarlar (eski)
  static const kCoins = 'coins';
  static const kGems = 'gems';
  static const kEnergy = 'energy';
  static const kLastEnergyMs = 'last_energy_ms';
  static const kHighScore = 'high_score';
  static const kSoundEnabled = 'sound_on';
  static const kMusicEnabled = 'music_on';
  static const kHapticEnabled = 'haptic_on';
  static const kNotifEnabled = 'notif_on';
  static const kRemoveAds = 'remove_ads';
  static const kPremiumThemes = 'premium_themes';
  static const kVipMember = 'vip_member';
  static const kSelectedTheme = 'selected_theme';
  static const kSelectedSkin = 'selected_skin';
  static const kSelectedAvatar = 'selected_avatar';
  static const kSelectedCharacter = 'selected_character';
  static const kPlayerName = 'player_name';
  static const kAchievements = 'achievements';
  static const kGamesPlayed = 'games_played';
  static const kLastDailyReward = 'last_daily_reward';
  static const kDailyStreak = 'daily_streak';
  static const kAdSessionCount = 'ad_session_count';
  static const kPlayStreakDays = 'play_streak_days';
  static const kLastPlayDate = 'last_play_date';
  static const kRevivedThisGame = 'revived_this_game';

  // Kalıcı oyun durumu
  static const kSavedBoard = 'saved_board';
  static const kSavedTray = 'saved_tray';
  static const kSavedScore = 'saved_score';
  static const kSavedCombo = 'saved_combo';
  static const kHasSavedGame = 'has_saved_game';

  // XP & seviye
  static const kPlayerXp = 'player_xp';
  static const kPlayerLevel = 'player_level';
  static const kSeasonXp = 'season_xp';
  static const kSeasonId = 'season_id';
  static const kBattlePassPremium = 'bp_premium';
  static const kBattlePassClaimed = 'bp_claimed'; // List<String> "0_free|1_premium"

  // Inventory (power-up sayıları)
  static const kInvBomb = 'inv_bomb';
  static const kInvLine = 'inv_line';
  static const kInvShuffle = 'inv_shuffle';
  static const kInvUndo = 'inv_undo';
  static const kInvHammer = 'inv_hammer';
  static const kInvSwap = 'inv_swap';
  static const kInvFreeze = 'inv_freeze';
  static const kInvRainbow = 'inv_rainbow';
  static const kInvMagnet = 'inv_magnet';

  // Adventure / level progression
  static const kAdventureLevel = 'adventure_current_level';
  static const kAdventureStars = 'adventure_stars'; // CSV "1-3,2-2,3-1"

  // Time attack / boss high scores
  static const kTimeAttackBest = 'ta_best';
  static const kZenBest = 'zen_best';
  static const kBossDefeated = 'boss_defeated_count';
  static const kDailyChallengeBest = 'daily_best';
  static const kDailyChallengeDate = 'daily_date';

  // Lucky Wheel
  static const kWheelLastSpinMs = 'wheel_last_spin';
  static const kWheelAdSpinsToday = 'wheel_ad_spins_today';
  static const kWheelAdSpinDate = 'wheel_ad_date';

  // Quests
  static const kDailyQuestsJson = 'quests_daily';
  static const kWeeklyQuestsJson = 'quests_weekly';
  static const kQuestsRefreshDay = 'quests_refresh_day';
  static const kQuestsCompletedTotal = 'quests_completed_total';

  // Owned items
  static const kOwnedSkins = 'owned_skins';
  static const kOwnedAvatars = 'owned_avatars';
  static const kOwnedCharacters = 'owned_characters';
  static const kOwnedThemes = 'owned_themes';

  // Leaderboard local
  static const kLeaderboardLocal = 'leaderboard_local'; // JSON list

  // Tutorial
  static const kTutorialDone = 'tutorial_done';

  // Locale
  static const kLocale = 'app_locale';

  // Notifications
  static const kLastNotifSetupMs = 'last_notif_setup';

  // VIP
  static const kVipExpiryMs = 'vip_expiry';

  // Telemetry
  static const kTotalLinesCleared = 'lines_cleared_total';
  static const kTotalCellsPlaced = 'cells_placed_total';
  static const kTotalScoreEver = 'score_total';
  static const kFirstLaunchMs = 'first_launch_ms';
  static const kInstallToken = 'install_token';
}
