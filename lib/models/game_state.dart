import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/audio_manager.dart';
import '../core/config.dart';
import '../core/constants.dart';
import 'block_shape.dart';
import 'player_data.dart';

/// 8x8 tahta hücre durumu — null=boş, Color=dolu.
typedef BoardCell = Color?;

class GameState extends ChangeNotifier {
  GameState({required this.playerData, required this.audio}) {
    reset();
  }

  final PlayerData playerData;
  final AudioManager audio;

  late List<List<BoardCell>> _board;
  List<List<BoardCell>> get board => _board;

  late List<BlockShape?> _tray;
  List<BlockShape?> get tray => _tray;

  int _score = 0;
  int _combo = 0;     // ardışık temizleme zinciri
  int _bestCombo = 0;
  bool _gameOver = false;
  bool _revivedThisGame = false;
  Set<Point<int>> _lastClearedCells = <Point<int>>{};
  // Drag preview
  List<Point<int>>? _previewCells;
  bool _previewValid = false;

  int get score => _score;
  int get combo => _combo;
  int get bestCombo => _bestCombo;
  bool get isGameOver => _gameOver;
  bool get revivedThisGame => _revivedThisGame;
  Set<Point<int>> get lastClearedCells => _lastClearedCells;
  List<Point<int>>? get previewCells => _previewCells;
  bool get previewValid => _previewValid;

  // ---------- Lifecycle
  void reset() {
    _board = List.generate(
      GameConstants.boardSize,
      (_) => List<BoardCell>.filled(GameConstants.boardSize, null, growable: false),
    );
    _tray = BlockShapeLibrary.randomTray(GameConstants.trayShapeCount);
    _score = 0;
    _combo = 0;
    _bestCombo = 0;
    _gameOver = false;
    _revivedThisGame = false;
    _lastClearedCells = <Point<int>>{};
    _previewCells = null;
    _previewValid = false;
    notifyListeners();
  }

  void newGame() {
    reset();
    playerData.registerPlay();
  }

  // ---------- Drag preview
  void setPreview(BlockShape shape, int gx, int gy) {
    final cells = <Point<int>>[];
    bool valid = true;
    for (final c in shape.cells) {
      final x = gx + c.x;
      final y = gy + c.y;
      if (x < 0 || x >= GameConstants.boardSize || y < 0 || y >= GameConstants.boardSize) {
        valid = false;
        cells.add(Point(x, y));
      } else if (_board[y][x] != null) {
        valid = false;
        cells.add(Point(x, y));
      } else {
        cells.add(Point(x, y));
      }
    }
    _previewCells = cells;
    _previewValid = valid;
    notifyListeners();
  }

  void clearPreview() {
    _previewCells = null;
    _previewValid = false;
    notifyListeners();
  }

  // ---------- Place
  /// Bir parçayı verilen sol-üst köşeden tahtaya yerleştirir.
  /// Başarılıysa true döner.
  bool tryPlace(int trayIndex, int gx, int gy) {
    final shape = _tray[trayIndex];
    if (shape == null) return false;
    if (!canPlace(shape, gx, gy)) return false;

    // Yerleştir
    for (final c in shape.cells) {
      final x = gx + c.x;
      final y = gy + c.y;
      _board[y][x] = shape.color;
    }
    final placedCells = shape.cells.length;
    _score += placedCells * GameConstants.placePointPerCell;
    _tray[trayIndex] = null;

    audio.place();
    audio.hapticLight();

    // Temizleme & combo
    final clears = _resolveClears();
    if (clears > 0) {
      _combo += 1;
      if (_combo > _bestCombo) _bestCombo = _combo;
      final mult = 1 + (_combo - 1) * (GameConstants.comboMultiplier - 1);
      final clearScore = clears * GameConstants.linePoints * mult;
      _score += clearScore.round();
      // Coin ödülü
      final coinReward = AppConfig.comboCoinReward * _combo;
      playerData.addCoins(coinReward);
      audio.clear();
      audio.hapticMedium();
      if (_combo >= 3) {
        playerData.unlockAchievement('combo_3');
        audio.combo();
      }
      if (_combo >= 5) {
        playerData.unlockAchievement('combo_5');
        audio.hapticHeavy();
      }
      playerData.unlockAchievement('first_clear');
    } else {
      _combo = 0;
    }

    // Tepside tüm parçalar bittiyse yenile
    if (_tray.every((s) => s == null)) {
      _tray = BlockShapeLibrary.randomTray(GameConstants.trayShapeCount);
    }

    // Skor hedefleri
    if (_score >= 1000) playerData.unlockAchievement('score_1k');
    if (_score >= 5000) playerData.unlockAchievement('score_5k');
    if (_score >= 10000) playerData.unlockAchievement('score_10k');

    // Game over kontrolü
    if (!_hasAnyValidMove()) {
      _gameOver = true;
      audio.gameOver();
    }

    clearPreview();
    notifyListeners();
    return true;
  }

  bool canPlace(BlockShape shape, int gx, int gy) {
    for (final c in shape.cells) {
      final x = gx + c.x;
      final y = gy + c.y;
      if (x < 0 || x >= GameConstants.boardSize) return false;
      if (y < 0 || y >= GameConstants.boardSize) return false;
      if (_board[y][x] != null) return false;
    }
    return true;
  }

  // ---------- Clear lines/columns
  /// Dolu satır/sütun sayısını tespit et, temizle ve sayısını döndür.
  int _resolveClears() {
    final size = GameConstants.boardSize;
    final fullRows = <int>[];
    final fullCols = <int>[];

    for (var y = 0; y < size; y++) {
      bool full = true;
      for (var x = 0; x < size; x++) {
        if (_board[y][x] == null) { full = false; break; }
      }
      if (full) fullRows.add(y);
    }
    for (var x = 0; x < size; x++) {
      bool full = true;
      for (var y = 0; y < size; y++) {
        if (_board[y][x] == null) { full = false; break; }
      }
      if (full) fullCols.add(x);
    }

    final cleared = <Point<int>>{};
    for (final y in fullRows) {
      for (var x = 0; x < size; x++) cleared.add(Point(x, y));
    }
    for (final x in fullCols) {
      for (var y = 0; y < size; y++) cleared.add(Point(x, y));
    }

    for (final p in cleared) {
      _board[p.y][p.x] = null;
    }
    _lastClearedCells = cleared;
    return fullRows.length + fullCols.length;
  }

  // ---------- Game over check
  bool _hasAnyValidMove() {
    for (final shape in _tray) {
      if (shape == null) continue;
      for (var y = 0; y < GameConstants.boardSize; y++) {
        for (var x = 0; x < GameConstants.boardSize; x++) {
          if (canPlace(shape, x, y)) return true;
        }
      }
    }
    return false;
  }

  // ---------- Power-ups
  /// Bomb: 3x3 alanı temizle (rastgele dolu 3x3 ya da merkez seçilen)
  bool useBomb({required int centerX, required int centerY}) {
    bool any = false;
    for (var dy = -1; dy <= 1; dy++) {
      for (var dx = -1; dx <= 1; dx++) {
        final x = centerX + dx;
        final y = centerY + dy;
        if (x < 0 || x >= GameConstants.boardSize || y < 0 || y >= GameConstants.boardSize) continue;
        if (_board[y][x] != null) {
          _board[y][x] = null;
          any = true;
        }
      }
    }
    if (any) {
      audio.clear();
      audio.hapticHeavy();
      notifyListeners();
    }
    return any;
  }

  /// Line clear: bir satırı tamamen temizle
  bool useLineClear(int rowIndex) {
    if (rowIndex < 0 || rowIndex >= GameConstants.boardSize) return false;
    bool any = false;
    for (var x = 0; x < GameConstants.boardSize; x++) {
      if (_board[rowIndex][x] != null) { _board[rowIndex][x] = null; any = true; }
    }
    if (any) {
      audio.clear();
      audio.hapticMedium();
      notifyListeners();
    }
    return any;
  }

  /// Shuffle: tepsi parçalarını yeniden üret
  void useShuffle() {
    _tray = BlockShapeLibrary.randomTray(GameConstants.trayShapeCount);
    audio.tap();
    if (!_hasAnyValidMove()) {
      _gameOver = true;
      audio.gameOver();
    }
    notifyListeners();
  }

  /// Revive: oyun bittiğinde tepside yer açıp oyunu sürdür
  void revive() {
    _gameOver = false;
    _revivedThisGame = true;
    // Tahtanın en alt iki satırını temizleyerek "ikinci şans" ver
    final size = GameConstants.boardSize;
    for (var y = size - 2; y < size; y++) {
      for (var x = 0; x < size; x++) {
        _board[y][x] = null;
      }
    }
    _tray = BlockShapeLibrary.randomTray(GameConstants.trayShapeCount);
    audio.victory();
    notifyListeners();
  }

  /// Final skoru kaydet — dışarıdan oyun bittiğinde çağrılır.
  Future<void> finalize() async {
    await playerData.setHighScore(_score);
    await playerData.incrementGamesPlayed();
  }

  // Test/debug helpers
  @visibleForTesting
  void debugFillRow(int y, Color c) {
    for (var x = 0; x < GameConstants.boardSize; x++) { _board[y][x] = c; }
    notifyListeners();
  }
}
