// ============================================================================
// NEXORA - Game Constants
// ============================================================================
// Single source of truth for tuning the game. Change values here, the rest
// of the codebase reacts.
// ----------------------------------------------------------------------------

class GameConstants {
  GameConstants._();

  // Board dimensions ----------------------------------------------------------
  static const int boardCols = 6;
  static const int boardRows = 9;

  // Number of distinct gem colors --------------------------------------------
  static const int gemColorCount = 5;

  // Minimum group size required to clear gems --------------------------------
  static const int minGroupSize = 2;

  // Score formula tuning -----------------------------------------------------
  // Score for a clear of size n: n * (n - 1) * baseScore
  static const int baseScore = 10;

  // NOVA threshold: cascade group of this size or more spawns a NOVA tile
  static const int novaThreshold = 6;

  // Energy: filled by clears. (n * n) energy per clear, this much fills bar.
  static const int energyMax = 200;

  // Game name + tagline ------------------------------------------------------
  static const String gameName = 'NEXORA';
  static const String tagline = 'Cascade the Cosmos';

  // Storage keys -------------------------------------------------------------
  static const String kHighScore = 'nexora_high_score';
  static const String kGamesPlayed = 'nexora_games_played';
  static const String kBestCascade = 'nexora_best_cascade';
}
