// ============================================================================
// NEXORA - Game State (core logic)
// ============================================================================
//
// Cells encode:
//   -1   : empty
//   0..4 : gem color index
//   100  : NOVA gem (clears row + column when tapped)
//
// All public methods that mutate state call notifyListeners() exactly once
// per atomic user action so the UI animates smoothly.
// ----------------------------------------------------------------------------
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../core/constants.dart';
import '../services/storage_service.dart';

/// Sentinel values used in the grid.
class CellKind {
  CellKind._();
  static const int empty = -1;
  static const int nova = 100;
}

/// A coordinate within the grid. Top-left is (row=0, col=0).
@immutable
class Cell {
  const Cell(this.row, this.col);
  final int row;
  final int col;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Cell && other.row == row && other.col == col);

  @override
  int get hashCode => Object.hash(row, col);
}

class GameState extends ChangeNotifier {
  GameState({required StorageService storage}) : _storage = storage {
    _highScore = _storage.highScore;
    _bestCascade = _storage.bestCascade;
    _initEmptyGrid();
  }

  final StorageService _storage;
  final Random _rng = Random();

  // Grid is row-major: _grid[row][col]
  late List<List<int>> _grid;

  int _score = 0;
  int _highScore = 0;
  int _energy = 0;
  int _bestCascade = 0;
  int _lastClearSize = 0;
  int _comboMultiplier = 0; // increases during chain reactions
  bool _gameOver = false;
  bool _supernovaArmed = false;
  bool _isProcessing = false;

  // Cells currently animating out (for board widget to overlay particles)
  final Set<Cell> _clearingCells = <Cell>{};

  // ---- Public getters ------------------------------------------------------
  List<List<int>> get grid => _grid;
  int get score => _score;
  int get highScore => _highScore;
  int get energy => _energy;
  int get energyMax => GameConstants.energyMax;
  int get bestCascade => _bestCascade;
  int get lastClearSize => _lastClearSize;
  int get comboMultiplier => _comboMultiplier;
  bool get gameOver => _gameOver;
  bool get supernovaArmed => _supernovaArmed;
  bool get isProcessing => _isProcessing;
  bool get canActivateSupernova => _energy >= GameConstants.energyMax;
  Set<Cell> get clearingCells => _clearingCells;
  int get rows => GameConstants.boardRows;
  int get cols => GameConstants.boardCols;

  int cellAt(int row, int col) {
    if (!_inBounds(row, col)) return CellKind.empty;
    return _grid[row][col];
  }

  // ---- Game lifecycle ------------------------------------------------------
  void newGame() {
    _score = 0;
    _energy = 0;
    _lastClearSize = 0;
    _comboMultiplier = 0;
    _gameOver = false;
    _supernovaArmed = false;
    _isProcessing = false;
    _clearingCells.clear();
    _fillGridRandom();
    // Avoid starting the board in an already-stuck state by re-rolling.
    int safety = 0;
    while (!_anyValidMoveExists() && safety < 8) {
      _fillGridRandom();
      safety++;
    }
    notifyListeners();
  }

  /// Toggle the supernova ready power.
  /// Has no effect if energy is not full.
  void armSupernova() {
    if (!canActivateSupernova || _isProcessing || _gameOver) return;
    _supernovaArmed = !_supernovaArmed;
    notifyListeners();
  }

  /// Handle a tap on cell (row, col). Resolves all cascading effects.
  Future<void> handleTap(int row, int col) async {
    if (_gameOver || _isProcessing) return;
    if (!_inBounds(row, col)) return;
    final int kind = _grid[row][col];
    if (kind == CellKind.empty) return;

    _isProcessing = true;
    notifyListeners();

    try {
      // Supernova: any tap clears ALL gems of that color from the board.
      if (_supernovaArmed && kind != CellKind.nova) {
        await _resolveSupernova(kind);
        _supernovaArmed = false;
        _energy = 0;
        return;
      }

      // NOVA tap: clears row + column.
      if (kind == CellKind.nova) {
        await _resolveNova(row, col);
        return;
      }

      // Normal tap: flood-fill same color.
      final List<Cell> group = _floodFill(row, col, kind);
      if (group.length < GameConstants.minGroupSize) {
        // Not enough to clear; ignore (visual feedback handled elsewhere).
        return;
      }
      await _resolveClear(group, originRow: row, originCol: col, novaEligible: true);
    } finally {
      _isProcessing = false;
      _supernovaArmed = false; // safety
      _checkGameOver();
      notifyListeners();
    }
  }

  // ---- Internal: building & filling the grid -------------------------------
  void _initEmptyGrid() {
    _grid = List<List<int>>.generate(
      GameConstants.boardRows,
      (_) => List<int>.filled(GameConstants.boardCols, CellKind.empty),
      growable: false,
    );
  }

  void _fillGridRandom() {
    for (int r = 0; r < GameConstants.boardRows; r++) {
      for (int c = 0; c < GameConstants.boardCols; c++) {
        _grid[r][c] = _rng.nextInt(GameConstants.gemColorCount);
      }
    }
  }

  bool _inBounds(int r, int c) =>
      r >= 0 &&
      r < GameConstants.boardRows &&
      c >= 0 &&
      c < GameConstants.boardCols;

  // ---- Internal: flood fill -----------------------------------------------
  List<Cell> _floodFill(int startRow, int startCol, int color) {
    if (color == CellKind.empty || color == CellKind.nova) {
      return const <Cell>[];
    }
    final List<Cell> result = <Cell>[];
    final Set<Cell> visited = <Cell>{};
    final List<Cell> stack = <Cell>[Cell(startRow, startCol)];

    while (stack.isNotEmpty) {
      final Cell c = stack.removeLast();
      if (!_inBounds(c.row, c.col)) continue;
      if (visited.contains(c)) continue;
      if (_grid[c.row][c.col] != color) continue;
      visited.add(c);
      result.add(c);
      stack.add(Cell(c.row - 1, c.col));
      stack.add(Cell(c.row + 1, c.col));
      stack.add(Cell(c.row, c.col - 1));
      stack.add(Cell(c.row, c.col + 1));
    }
    return result;
  }

  // ---- Internal: clearing & cascading -------------------------------------
  Future<void> _resolveClear(
    List<Cell> cells, {
    required int originRow,
    required int originCol,
    required bool novaEligible,
  }) async {
    if (cells.isEmpty) return;

    final int n = cells.length;
    _lastClearSize = n;
    if (n > _bestCascade) {
      _bestCascade = n;
      await _storage.setBestCascade(_bestCascade);
    }
    _comboMultiplier += 1;
    final int gained = n * (n - 1) * GameConstants.baseScore * _comboMultiplier;
    _score += gained;

    // Energy: n * n, capped.
    _energy = (_energy + n * n).clamp(0, GameConstants.energyMax);

    // Mark cells for clear animation.
    _clearingCells
      ..clear()
      ..addAll(cells);
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 220));

    // Empty cells.
    for (final Cell c in cells) {
      _grid[c.row][c.col] = CellKind.empty;
    }

    // Spawn NOVA at origin if threshold met.
    if (novaEligible && n >= GameConstants.novaThreshold) {
      if (_inBounds(originRow, originCol)) {
        _grid[originRow][originCol] = CellKind.nova;
      }
    }

    _clearingCells.clear();
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 60));

    // Apply gravity, then refill from top, then check for chain reactions.
    _applyGravity();
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 140));

    _refillFromTop();
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 140));

    // Auto-chain: detect any group of >= minGroupSize that exists after
    // refill caused by lucky drops. We only chain NOVAs (placed already)
    // are NOT auto-triggered. If a refill produced a clearable group at the
    // same color as the just-cleared one, we cascade it for combo flow.
    await _maybeAutoCascade();

    if (_score > _highScore) {
      _highScore = _score;
      await _storage.setHighScore(_highScore);
    }
  }

  Future<void> _maybeAutoCascade() async {
    // Find largest group on board (deterministic for stability).
    final List<Cell>? best = _largestExistingGroup();
    if (best == null || best.length < GameConstants.minGroupSize + 1) {
      // Reset combo if we don't auto-chain. (Combos must be earned by tapping
      // again; refill auto-clears only happen when a sizeable group lands.)
      _comboMultiplier = 0;
      return;
    }
    // Auto-cascade only when the lucky drop yields a >=3 group.
    final Cell origin = best.first;
    await _resolveClear(
      best,
      originRow: origin.row,
      originCol: origin.col,
      novaEligible: true,
    );
  }

  List<Cell>? _largestExistingGroup() {
    final List<List<bool>> seen = List<List<bool>>.generate(
      GameConstants.boardRows,
      (_) => List<bool>.filled(GameConstants.boardCols, false),
      growable: false,
    );
    List<Cell>? best;
    for (int r = 0; r < GameConstants.boardRows; r++) {
      for (int c = 0; c < GameConstants.boardCols; c++) {
        if (seen[r][c]) continue;
        final int kind = _grid[r][c];
        if (kind == CellKind.empty || kind == CellKind.nova) {
          seen[r][c] = true;
          continue;
        }
        final List<Cell> group = _floodFill(r, c, kind);
        for (final Cell g in group) {
          seen[g.row][g.col] = true;
        }
        if (group.length >= GameConstants.minGroupSize) {
          if (best == null || group.length > best.length) best = group;
        }
      }
    }
    return best;
  }

  Future<void> _resolveNova(int row, int col) async {
    final List<Cell> targets = <Cell>[];
    for (int c = 0; c < GameConstants.boardCols; c++) {
      if (_grid[row][c] != CellKind.empty) targets.add(Cell(row, c));
    }
    for (int r = 0; r < GameConstants.boardRows; r++) {
      if (r != row && _grid[r][col] != CellKind.empty) {
        targets.add(Cell(r, col));
      }
    }
    if (targets.isEmpty) return;

    _comboMultiplier += 1;
    final int n = targets.length;
    _score += n * 50 * _comboMultiplier;
    _energy = (_energy + n * 4).clamp(0, GameConstants.energyMax);

    _clearingCells
      ..clear()
      ..addAll(targets);
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 280));

    for (final Cell t in targets) {
      _grid[t.row][t.col] = CellKind.empty;
    }
    _clearingCells.clear();
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 80));

    _applyGravity();
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 140));
    _refillFromTop();
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 140));

    await _maybeAutoCascade();

    if (_score > _highScore) {
      _highScore = _score;
      await _storage.setHighScore(_highScore);
    }
  }

  Future<void> _resolveSupernova(int color) async {
    final List<Cell> targets = <Cell>[];
    for (int r = 0; r < GameConstants.boardRows; r++) {
      for (int c = 0; c < GameConstants.boardCols; c++) {
        if (_grid[r][c] == color) targets.add(Cell(r, c));
      }
    }
    if (targets.isEmpty) return;

    _comboMultiplier += 1;
    final int n = targets.length;
    _score += n * 100 * _comboMultiplier;

    _clearingCells
      ..clear()
      ..addAll(targets);
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 320));

    for (final Cell t in targets) {
      _grid[t.row][t.col] = CellKind.empty;
    }
    _clearingCells.clear();
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 80));

    _applyGravity();
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 140));
    _refillFromTop();
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 140));

    await _maybeAutoCascade();

    if (_score > _highScore) {
      _highScore = _score;
      await _storage.setHighScore(_highScore);
    }
  }

  // ---- Internal: gravity & refill ------------------------------------------
  void _applyGravity() {
    for (int c = 0; c < GameConstants.boardCols; c++) {
      int writeRow = GameConstants.boardRows - 1;
      for (int r = GameConstants.boardRows - 1; r >= 0; r--) {
        if (_grid[r][c] != CellKind.empty) {
          final int v = _grid[r][c];
          if (writeRow != r) {
            _grid[writeRow][c] = v;
            _grid[r][c] = CellKind.empty;
          }
          writeRow--;
        }
      }
    }
  }

  void _refillFromTop() {
    for (int c = 0; c < GameConstants.boardCols; c++) {
      for (int r = 0; r < GameConstants.boardRows; r++) {
        if (_grid[r][c] == CellKind.empty) {
          _grid[r][c] = _rng.nextInt(GameConstants.gemColorCount);
        }
      }
    }
  }

  // ---- Internal: game-over detection ---------------------------------------
  bool _anyValidMoveExists() {
    final List<List<bool>> seen = List<List<bool>>.generate(
      GameConstants.boardRows,
      (_) => List<bool>.filled(GameConstants.boardCols, false),
      growable: false,
    );
    for (int r = 0; r < GameConstants.boardRows; r++) {
      for (int c = 0; c < GameConstants.boardCols; c++) {
        if (seen[r][c]) continue;
        final int kind = _grid[r][c];
        if (kind == CellKind.empty) {
          seen[r][c] = true;
          continue;
        }
        // NOVA always counts as a valid move.
        if (kind == CellKind.nova) return true;
        final List<Cell> g = _floodFill(r, c, kind);
        for (final Cell gc in g) {
          seen[gc.row][gc.col] = true;
        }
        if (g.length >= GameConstants.minGroupSize) return true;
      }
    }
    return false;
  }

  void _checkGameOver() {
    if (_gameOver) return;
    if (canActivateSupernova) return; // Player can break stuck state.
    if (_anyValidMoveExists()) return;
    _gameOver = true;
    _storage.incrementGamesPlayed();
  }
}
