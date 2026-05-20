import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:vibration/vibration.dart';

import '../models/player_data.dart';

/// Ses & haptik yöneticisi. Asset eksikse sessizce yutar (oyun bozulmaz).
/// Geniş SFX kütüphanesi: place, clear, combo, coin, tap, error, gameOver,
/// victory, levelUp, bossHit, bossDie, swoosh, magic, click, unlock, woosh.
class AudioManager {
  AudioManager();

  PlayerData? _player;
  final AudioPlayer _sfxPlayer = AudioPlayer(playerId: 'sfx')..setReleaseMode(ReleaseMode.stop);
  final AudioPlayer _sfxPlayer2 = AudioPlayer(playerId: 'sfx2')..setReleaseMode(ReleaseMode.stop);
  final AudioPlayer _bgPlayer = AudioPlayer(playerId: 'bgm')..setReleaseMode(ReleaseMode.loop);
  bool _bgmStarted = false;
  String? _currentBgm;
  bool _hasVibrator = false;

  Future<void> init(PlayerData playerData) async {
    _player = playerData;
    await _sfxPlayer.setReleaseMode(ReleaseMode.stop);
    await _sfxPlayer2.setReleaseMode(ReleaseMode.stop);
    await _bgPlayer.setReleaseMode(ReleaseMode.loop);
    try { _hasVibrator = await Vibration.hasVibrator() ?? false; } catch (_) { _hasVibrator = false; }
  }

  bool get _soundOn => _player?.soundEnabled ?? true;
  bool get _hapticOn => _player?.hapticEnabled ?? true;
  bool get _musicOn => _player?.musicEnabled ?? true;

  Future<void> _safePlay(String asset, {double volume = 0.7, bool secondary = false}) async {
    if (!_soundOn) return;
    final player = secondary ? _sfxPlayer2 : _sfxPlayer;
    try {
      await player.stop();
      await player.play(AssetSource(asset), volume: volume);
    } catch (_) {/* asset yoksa sessizce yut */}
  }

  // SFX Library (asset/ paths under assets/sounds/sfx/)
  Future<void> place() => _safePlay('sounds/sfx/place.mp3', volume: 0.55);
  Future<void> clear() => _safePlay('sounds/sfx/clear.mp3', volume: 0.85);
  Future<void> combo() => _safePlay('sounds/sfx/combo.mp3', volume: 0.9);
  Future<void> coin() => _safePlay('sounds/sfx/coin.mp3', volume: 0.7, secondary: true);
  Future<void> tap() => _safePlay('sounds/sfx/tap.mp3', volume: 0.4);
  Future<void> error() => _safePlay('sounds/sfx/error.mp3', volume: 0.5);
  Future<void> gameOver() => _safePlay('sounds/sfx/gameover.mp3', volume: 0.7);
  Future<void> victory() => _safePlay('sounds/sfx/victory.mp3', volume: 0.85);
  Future<void> levelUp() => _safePlay('sounds/sfx/levelup.mp3', volume: 0.85);
  Future<void> bossHit() => _safePlay('sounds/sfx/boss_hit.mp3', volume: 0.7);
  Future<void> bossDie() => _safePlay('sounds/sfx/boss_die.mp3', volume: 0.95);
  Future<void> swoosh() => _safePlay('sounds/sfx/swoosh.mp3', volume: 0.5);
  Future<void> magic() => _safePlay('sounds/sfx/magic.mp3', volume: 0.7);
  Future<void> unlock() => _safePlay('sounds/sfx/unlock.mp3', volume: 0.7);
  Future<void> wheelTick() => _safePlay('sounds/sfx/tick.mp3', volume: 0.4);
  Future<void> wheelWin() => _safePlay('sounds/sfx/wheel_win.mp3', volume: 0.9);
  Future<void> rewardChime() => _safePlay('sounds/sfx/chime.mp3', volume: 0.85);

  /// BGM — track'e göre değiştir (home, game, boss, adventure).
  Future<void> startBgm({String track = 'main'}) async {
    if (!_musicOn) return;
    if (_bgmStarted && _currentBgm == track) return;
    try {
      final asset = 'sounds/music/$track.mp3';
      await _bgPlayer.stop();
      await _bgPlayer.play(AssetSource(asset), volume: 0.25);
      _bgmStarted = true;
      _currentBgm = track;
    } catch (_) {/* yoksa sessiz */}
  }

  Future<void> stopBgm() async {
    try { await _bgPlayer.stop(); } catch (_) {}
    _bgmStarted = false;
    _currentBgm = null;
  }

  Future<void> setMusicVolume(double v) async {
    try { await _bgPlayer.setVolume(v.clamp(0, 1)); } catch (_) {}
  }

  // Haptic
  Future<void> hapticLight() async { if (!_hapticOn) return; await HapticFeedback.lightImpact(); }
  Future<void> hapticMedium() async { if (!_hapticOn) return; await HapticFeedback.mediumImpact(); }
  Future<void> hapticHeavy() async { if (!_hapticOn) return; await HapticFeedback.heavyImpact(); }
  Future<void> hapticSelect() async { if (!_hapticOn) return; await HapticFeedback.selectionClick(); }

  /// Cihaz titreşim motoru ile özel paternler.
  Future<void> vibratePattern(List<int> pattern) async {
    if (!_hapticOn || !_hasVibrator) return;
    try { await Vibration.vibrate(pattern: pattern, intensities: List.filled(pattern.length, 200)); } catch (_) {}
  }

  Future<void> vibrateSuccess() => vibratePattern([0, 50, 80, 80]);
  Future<void> vibrateBigClear() => vibratePattern([0, 100, 50, 200]);
  Future<void> vibrateBoss() => vibratePattern([0, 200, 100, 300]);

  void dispose() {
    _sfxPlayer.dispose();
    _sfxPlayer2.dispose();
    _bgPlayer.dispose();
  }
}
