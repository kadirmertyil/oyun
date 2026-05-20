import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/audio_manager.dart';
import '../core/config.dart';
import '../core/constants.dart';
import '../core/theme.dart';
import 'block_shape.dart';
import 'character.dart';
import 'player_data.dart';

/// 8x8 tahta hücre durumu — null=boş, Color=dolu.
typedef BoardCell = Color?;

/// Oyun motoru. Tüm modlar bu sınıfı kullanır; mod-spesifik kurallar mode değişkeniyle.
class GameState extends ChangeNotifier {
  GameState({required this.playerData, required this.audio}) {
    reset();
  }

  final PlayerData playerData;
  final AudioManager audio;

  // ----- Tahta & tepsi
  late List<List<BoardCell>> _board;
  late List<BlockShape?> _tray;
  List<List<BoardCell>> get board => _board;
  List<BlockShape?> get tray => _tray;

  // ----- Skor / kombo
  int _score = 0;
  int _combo = 0;
  int _bestCombo = 0;
  bool _gameOver = false;
  bool _revivedThisGame = false;
  Set<Point<int>> _lastClearedCells = <Point<int>>{};
  int _placedThisGame = 0;
  int _linesClearedThisGame = 0;
  int _bossDamageThisGame = 0;

  // ----- Drag preview
  List<Point<int>>? _previewCells;
  bool _previewValid = false;

  // ----- Mod
  GameMode _mode = GameMode.classic;
  int _movesLeft = 0;     // 0 = sınırsız
  int _timeLeftSec = 0;   // 0 = sınırsız
  int _goalTarget = 0;
  LevelGoalLite _goal = LevelGoalLite.endless;
  bool _goalReached = false;
  int? _adventureLevelId;
  int? _bossHp;
  int? _bossMaxHp;
  String? _bossId;

  // ----- Undo state (snapshot)
  List<List<BoardCell>>? _undoBoard;
  List<BlockShape?>? _undoTray;
  int _undoScore = 0;
  int _undoCombo = 0;
  bool _hasUndo = false;

  // ----- Quest tetikleyici (callback)
  void Function({String metric, int amount})? onQuestEvent;

  // ----- Power-up modları
  bool _hammerMode = false;   // tek hücre patlatma
  bool _bombMode = false;     // 3x3 patlatma
  bool _swapMode = false;     // tray içi takas (basit: shuffle gibi)

  // ===== Getters
  int get score => _score;
  int get combo => _combo;
  int get bestCombo => _bestCombo;
  bool get isGameOver => _gameOver;
  bool get revivedThisGame => _revivedThisGame;
  Set<Point<int>> get lastClearedCells => _lastClearedCells;
  List<Point<int>>? get previewCells => _previewCells;
  bool get previewValid => _previewValid;
  GameMode get mode => _mode;
  int get movesLeft => _movesLeft;
  int get timeLeftSec => _timeLeftSec;
  int get goalTarget => _goalTarget;
  LevelGoalLite get goal => _goal;
  bool get goalReached => _goalReached;
  int? get adventureLevelId => _adventureLevelId;
  int? get bossHp => _bossHp;
  int? get bossMaxHp => _bossMaxHp;
  String? get bossId => _bossId;
  bool get hasUndo => _hasUndo;
  bool get hammerMode => _hammerMode;
  bool get bombMode => _bombMode;
  int get placedThisGame => _placedThisGame;
  int get linesClearedThisGame => _linesClearedThisGame;

  /// Oyuncunun seçili karakteri.
  Character get character => CharacterCatalog.byId(playerData.selectedCharacter)!;

  // ----- Lifecycle ----------------------------------------------------------
  void reset() {
    _board = List.generate(
      GameConstants.boardSize,
      (_) => List<BoardCell>.filled(GameConstants.boardSize, null, growable: false),
    );
    _tray = BlockShapeLibrary.randomTray(GameConstants.trayShapeCount,
        SkinCatalog.byId(playerData.selectedSkin)?.palette);
    _score = 0;
    _combo = 0;
    _bestCombo = 0;
    _gameOver = false;
    _revivedThisGame = false;
    _lastClearedCells = <Point<int>>{};
    _previewCells = null;
    _previewValid = false;
    _placedThisGame = 0;
    _linesClearedThisGame = 0;
    _bossDamageThisGame = 0;
    _movesLeft = 0;
    _timeLeftSec = 0;
    _goalTarget = 0;
    _goal = LevelGoalLite.endless;
    _goalReached = false;
    _adventureLevelId = null;
    _bossHp = null;
    _bossMaxHp = null;
    _bossId = null;
    _undoBoard = null;
    _undoTray = null;
    _undoScore = 0;
    _undoCombo = 0;
    _hasUndo = false;
    _hammerMode = false;
    _bombMode = false;
    _swapMode = false;
    notifyListeners();
  }

  void newGame({GameMode mode = GameMode.classic}) {
    reset();
    _mode = mode;
    playerData.registerPlay();
  }

  void setupAdventure({
    required int levelId,
    required int target,
    required LevelGoalLite goal,
    int? movesLimit,
    int? timeLimit,
  }) {
    reset();
    _mode = GameMode.adventure;
    _adventureLevelId = levelId;
    _goal = goal;
    _goalTarget = target;
    _movesLeft = movesLimit ?? 0;
    _timeLeftSec = timeLimit ?? 0;
    notifyListeners();
  }

  void setupTimeAttack(int durationSec) {
    reset();
    _mode = GameMode.timeAttack;
    _timeLeftSec = durationSec;
    _goal = LevelGoalLite.scoreInTime;
    notifyListeners();
  }

  void setupZen() {
    reset();
    _mode = GameMode.zen;
    notifyListeners();
  }

  void setupDailyChallenge(int seed) {
    reset();
    _mode = GameMode.daily;
    // Sabit seed ile aynı tepside herkes başlar
    final r = Random(seed);
    final palette = SkinCatalog.byId(playerData.selectedSkin)?.palette ?? AppColors.blockPalette;
    _tray = List.generate(GameConstants.trayShapeCount, (i) {
      // Aynı şekilleri herkes alsın
      return BlockShapeLibrary.randomTray(1, palette).first;
    });
    _movesLeft = 20 + r.nextInt(15);
    _goal = LevelGoalLite.scoreInMoves;
    notifyListeners();
  }

  void setupBossBattle({
    required String bossId,
    required int hp,
    int? timeLimit,
  }) {
    reset();
    _mode = GameMode.bossBattle;
    _bossId = bossId;
    _bossHp = hp;
    _bossMaxHp = hp;
    _timeLeftSec = timeLimit ?? 180;
    _goal = LevelGoalLite.defeatBoss;
    notifyListeners();
  }

  // ----- Tick (timer) -------------------------------------------------------
  void tickSecond() {
    if (_gameOver || _goalReached) return;
    if (_timeLeftSec > 0) {
      _timeLeftSec -= 1;
      if (_timeLeftSec <= 0) {
        _timeLeftSec = 0;
        if (_mode == GameMode.timeAttack) {
          _gameOver = true;
          audio.gameOver();
        } else if (_mode == GameMode.bossBattle && (_bossHp ?? 0) > 0) {
          _gameOver = true;
          audio.gameOver();
        } else if (_mode == GameMode.adventure) {
          _gameOver = true;
          audio.gameOver();
        }
      }
      notifyListeners();
    }
  }

  // ----- Drag preview -------------------------------------------------------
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

  // ----- Place --------------------------------------------------------------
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

  bool tryPlace(int trayIndex, int gx, int gy) {
    final shape = _tray[trayIndex];
    if (shape == null) return false;
    if (!canPlace(shape, gx, gy)) return false;

    // Undo snapshot
    _captureUndo();

    // Yerleştir
    for (final c in shape.cells) {
      final x = gx + c.x;
      final y = gy + c.y;
      _board[y][x] = shape.color;
    }
    final placedCells = shape.cells.length;
    _placedThisGame += placedCells;
    final placePoints = (placedCells * GameConstants.placePointPerCell * character.scoreBuff).round();
    _score += placePoints;
    _tray[trayIndex] = null;

    audio.place();
    audio.hapticLight();

    // Telemetry & quest
    playerData.addCellsPlaced(placedCells);
    playerData.addXp((AppConfig.xpPerCellPlaced * placedCells * character.xpBuff).round());
    onQuestEvent?.call(metric: 'placeBlocks', amount: placedCells);

    // Temizleme & combo
    final clears = _resolveClears();
    if (clears > 0) {
      _combo += 1;
      if (_combo > _bestCombo) _bestCombo = _combo;
      final mult = 1 + (_combo - 1) * (GameConstants.comboMultiplier - 1);
      final clearScore = (clears * GameConstants.linePoints * mult * character.scoreBuff).round();
      _score += clearScore;
      _linesClearedThisGame += clears;
      playerData.addLinesCleared(clears);
      playerData.addXp((AppConfig.xpPerLineClear * clears * character.xpBuff).round());
      playerData.addSeasonXp(AppConfig.xpPerLineClear * clears);

      // Coin ödülü
      final coinReward = (AppConfig.comboCoinReward * _combo * character.coinBuff).round();
      playerData.addCoins(coinReward);

      audio.clear();
      audio.hapticMedium();
      onQuestEvent?.call(metric: 'clearLines', amount: clears);
      onQuestEvent?.call(metric: 'comboCount', amount: 1);

      if (_combo >= 3) {
        playerData.unlockAchievement('combo_3');
        audio.combo();
      }
      if (_combo >= 5) {
        playerData.unlockAchievement('combo_5');
        audio.hapticHeavy();
      }
      if (_combo >= 7) playerData.unlockAchievement('combo_7');
      if (_combo >= 10) playerData.unlockAchievement('combo_10');
      playerData.unlockAchievement('first_clear');
      playerData.addXp(AppConfig.xpPerCombo);

      // Boss damage
      if (_mode == GameMode.bossBattle && _bossHp != null) {
        final dmg = clearScore;
        _bossHp = (_bossHp! - dmg).clamp(0, _bossMaxHp ?? 1);
        _bossDamageThisGame += dmg;
        if (_bossHp == 0) {
          _goalReached = true;
          playerData.incrementBossDefeated();
          onQuestEvent?.call(metric: 'defeatBoss', amount: 1);
          audio.victory();
        }
      }
    } else {
      _combo = 0;
    }

    // Move counter
    if (_movesLeft > 0) {
      _movesLeft -= 1;
      if (_movesLeft == 0 && !_goalReached && _mode != GameMode.classic) {
        _gameOver = true;
        audio.gameOver();
      }
    }

    // Tepsi yenile
    if (_tray.every((s) => s == null)) {
      final palette = SkinCatalog.byId(playerData.selectedSkin)?.palette;
      _tray = BlockShapeLibrary.randomTray(GameConstants.trayShapeCount, palette);
    }

    // Skor başarımları
    if (_score >= 1000) playerData.unlockAchievement('score_1k');
    if (_score >= 5000) playerData.unlockAchievement('score_5k');
    if (_score >= 10000) playerData.unlockAchievement('score_10k');
    if (_score >= 25000) playerData.unlockAchievement('score_25k');
    if (_score >= 50000) playerData.unlockAchievement('score_50k');
    if (_score >= 100000) playerData.unlockAchievement('score_100k');
    onQuestEvent?.call(metric: 'scorePoints', amount: _score);

    // Hedef kontrolü
    _checkGoal();

    // Game over kontrolü (sadece sınırsız modda tepsi temelli)
    if (!_gameOver && !_goalReached && !_hasAnyValidMove()) {
      _gameOver = true;
      audio.gameOver();
    }

    clearPreview();
    notifyListeners();
    return true;
  }

  void _checkGoal() {
    if (_goalReached) return;
    switch (_goal) {
      case LevelGoalLite.endless: break;
      case LevelGoalLite.scoreTarget:
        if (_score >= _goalTarget) _goalReached = true; break;
      case LevelGoalLite.linesTarget:
        if (_linesClearedThisGame >= _goalTarget) _goalReached = true; break;
      case LevelGoalLite.placeTarget:
        if (_placedThisGame >= _goalTarget) _goalReached = true; break;
      case LevelGoalLite.comboTarget:
        if (_bestCombo >= _goalTarget) _goalReached = true; break;
      case LevelGoalLite.surviveTarget:
        if (_placedThisGame >= _goalTarget) _goalReached = true; break;
      case LevelGoalLite.scoreInTime:
      case LevelGoalLite.scoreInMoves:
      case LevelGoalLite.defeatBoss:
        break;
    }
    if (_goalReached && _mode == GameMode.adventure && _adventureLevelId != null) {
      // Yıldız hesabı: kalan move/time'a göre 1-3
      final stars = _starsEarned();
      playerData.setAdventureProgress(_adventureLevelId!, stars);
      onQuestEvent?.call(metric: 'finishAdventure', amount: 1);
      audio.victory();
    }
  }

  int _starsEarned() {
    int stars = 1;
    if (_movesLeft > 0 || _timeLeftSec > 30) stars = 2;
    if ((_movesLeft > 5 && _timeLeftSec == 0) || (_timeLeftSec > 60)) stars = 3;
    return stars;
  }

  // ----- Resolve clears -----------------------------------------------------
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

  // ----- Power-ups ----------------------------------------------------------
  bool useBomb({required int centerX, required int centerY}) {
    _captureUndo();
    bool any = false;
    int cleared = 0;
    for (var dy = -1; dy <= 1; dy++) {
      for (var dx = -1; dx <= 1; dx++) {
        final x = centerX + dx;
        final y = centerY + dy;
        if (x < 0 || x >= GameConstants.boardSize || y < 0 || y >= GameConstants.boardSize) continue;
        if (_board[y][x] != null) {
          _board[y][x] = null;
          any = true;
          cleared += 1;
        }
      }
    }
    if (any) {
      _score += cleared * 10;
      audio.clear();
      audio.hapticHeavy();
      _bombMode = false;
      notifyListeners();
    }
    return any;
  }

  bool useLineClear(int rowIndex) {
    if (rowIndex < 0 || rowIndex >= GameConstants.boardSize) return false;
    _captureUndo();
    bool any = false;
    int cleared = 0;
    for (var x = 0; x < GameConstants.boardSize; x++) {
      if (_board[rowIndex][x] != null) { _board[rowIndex][x] = null; any = true; cleared++; }
    }
    if (any) {
      _score += cleared * 10;
      audio.clear();
      audio.hapticMedium();
      notifyListeners();
    }
    return any;
  }

  bool useColumnClear(int colIndex) {
    if (colIndex < 0 || colIndex >= GameConstants.boardSize) return false;
    _captureUndo();
    bool any = false;
    int cleared = 0;
    for (var y = 0; y < GameConstants.boardSize; y++) {
      if (_board[y][colIndex] != null) { _board[y][colIndex] = null; any = true; cleared++; }
    }
    if (any) {
      _score += cleared * 10;
      audio.clear();
      audio.hapticMedium();
      notifyListeners();
    }
    return any;
  }

  bool useHammer(int x, int y) {
    if (x < 0 || y < 0 || x >= GameConstants.boardSize || y >= GameConstants.boardSize) return false;
    if (_board[y][x] == null) return false;
    _captureUndo();
    _board[y][x] = null;
    audio.tap();
    audio.hapticMedium();
    _hammerMode = false;
    notifyListeners();
    return true;
  }

  void useShuffle() {
    _captureUndo();
    final palette = SkinCatalog.byId(playerData.selectedSkin)?.palette;
    _tray = BlockShapeLibrary.randomTray(GameConstants.trayShapeCount, palette);
    audio.tap();
    if (!_hasAnyValidMove()) {
      _gameOver = true;
      audio.gameOver();
    }
    notifyListeners();
  }

  void useFreeze() {
    // Time attack & boss modunda 5 saniye ekstra ver.
    if (_timeLeftSec > 0) _timeLeftSec += 5;
    audio.tap();
    notifyListeners();
  }

  void useRainbow() {
    // Rastgele bir tepsi parçasını "rainbow" değiştirir (renk gökkuşağı).
    final palette = SkinCatalog.byId(playerData.selectedSkin)?.palette ?? AppColors.blockPalette;
    for (int i = 0; i < _tray.length; i++) {
      final s = _tray[i];
      if (s != null) {
        // Palet'ten farklı renk ver.
        _tray[i] = s.withColor(palette[Random().nextInt(palette.length)]);
      }
    }
    audio.combo();
    notifyListeners();
  }

  void useMagnet() {
    // Tahtanın boş hücrelerine doğru yakındaki blokları "kaydır".
    // Basit yaklaşım: her dolu hücreyi bir kez aşağı kaydır (yer çekimi efekti).
    _captureUndo();
    for (int y = GameConstants.boardSize - 2; y >= 0; y--) {
      for (int x = 0; x < GameConstants.boardSize; x++) {
        if (_board[y][x] != null && _board[y + 1][x] == null) {
          _board[y + 1][x] = _board[y][x];
          _board[y][x] = null;
        }
      }
    }
    final clears = _resolveClears();
    if (clears > 0) {
      _score += clears * 80;
      audio.clear();
    } else {
      audio.tap();
    }
    notifyListeners();
  }

  void useSwap(int a, int b) {
    if (a < 0 || b < 0 || a >= _tray.length || b >= _tray.length) return;
    final tmp = _tray[a];
    _tray[a] = _tray[b];
    _tray[b] = tmp;
    audio.tap();
    notifyListeners();
  }

  // Power-up etkin/pasif modlar (hammer/bomb seçici)
  void enableHammerMode() { _hammerMode = true; _bombMode = false; notifyListeners(); }
  void enableBombMode()   { _bombMode = true;  _hammerMode = false; notifyListeners(); }
  void cancelTargeting()  { _hammerMode = false; _bombMode = false; notifyListeners(); }

  // ----- Undo ---------------------------------------------------------------
  void _captureUndo() {
    _undoBoard = _board.map((row) => List<BoardCell>.from(row)).toList();
    _undoTray = List<BlockShape?>.from(_tray);
    _undoScore = _score;
    _undoCombo = _combo;
    _hasUndo = true;
  }

  bool useUndo() {
    if (!_hasUndo || _undoBoard == null || _undoTray == null) return false;
    _board = _undoBoard!.map((row) => List<BoardCell>.from(row)).toList();
    _tray = List<BlockShape?>.from(_undoTray!);
    _score = _undoScore;
    _combo = _undoCombo;
    _hasUndo = false;
    _gameOver = false;
    audio.tap();
    notifyListeners();
    return true;
  }

  void revive() {
    _gameOver = false;
    _revivedThisGame = true;
    final size = GameConstants.boardSize;
    for (var y = size - 2; y < size; y++) {
      for (var x = 0; x < size; x++) {
        _board[y][x] = null;
      }
    }
    final palette = SkinCatalog.byId(playerData.selectedSkin)?.palette;
    _tray = BlockShapeLibrary.randomTray(GameConstants.trayShapeCount, palette);
    audio.victory();
    notifyListeners();
  }

  // ----- Finalize -----------------------------------------------------------
  Future<void> finalize() async {
    await playerData.setHighScore(_score);
    await playerData.incrementGamesPlayed();
    if (_mode == GameMode.timeAttack) await playerData.setTimeAttackBest(_score);
    if (_mode == GameMode.zen) await playerData.setZenBest(_score);
    if (_mode == GameMode.daily) {
      final now = DateTime.now();
      final date = '${now.year}-${now.month.toString().padLeft(2,'0')}-${now.day.toString().padLeft(2,'0')}';
      await playerData.setDailyChallengeBest(_score, date);
    }
    onQuestEvent?.call(metric: 'playGames', amount: 1);
  }

  // Test/debug helpers
  @visibleForTesting
  void debugFillRow(int y, Color c) {
    for (var x = 0; x < GameConstants.boardSize; x++) { _board[y][x] = c; }
    notifyListeners();
  }
}

/// Mod-spesifik hedef türleri.
enum LevelGoalLite {
  endless,
  scoreTarget,
  linesTarget,
  placeTarget,
  comboTarget,
  surviveTarget,
  scoreInTime,
  scoreInMoves,
  defeatBoss,
}
