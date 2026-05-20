// ============================================================================
// NEXORA - Storage Service (high score, stats persistence)
// ============================================================================
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants.dart';

class StorageService {
  StorageService._(this._prefs);

  final SharedPreferences _prefs;

  static Future<StorageService> create() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return StorageService._(prefs);
  }

  // High score ---------------------------------------------------------------
  int get highScore => _prefs.getInt(GameConstants.kHighScore) ?? 0;

  Future<void> setHighScore(int v) => _prefs.setInt(GameConstants.kHighScore, v);

  // Games played ------------------------------------------------------------
  int get gamesPlayed => _prefs.getInt(GameConstants.kGamesPlayed) ?? 0;

  Future<void> incrementGamesPlayed() =>
      _prefs.setInt(GameConstants.kGamesPlayed, gamesPlayed + 1);

  // Best cascade ------------------------------------------------------------
  int get bestCascade => _prefs.getInt(GameConstants.kBestCascade) ?? 0;

  Future<void> setBestCascade(int v) =>
      _prefs.setInt(GameConstants.kBestCascade, v);
}
