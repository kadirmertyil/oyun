import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

import '../models/player_data.dart';

/// Ses & haptik yöneticisi. Asset eksikse sessizce yutar (oyun bozulmaz).
class AudioManager {
  AudioManager();

  PlayerData? _player;
  final AudioPlayer _sfxPlayer = AudioPlayer(playerId: 'sfx')..setReleaseMode(ReleaseMode.stop);
  final AudioPlayer _bgPlayer = AudioPlayer(playerId: 'bgm')..setReleaseMode(ReleaseMode.loop);
  bool _bgmStarted = false;

  Future<void> init(PlayerData playerData) async {
    _player = playerData;
    await _sfxPlayer.setReleaseMode(ReleaseMode.stop);
    await _bgPlayer.setReleaseMode(ReleaseMode.loop);
  }

  bool get _soundOn => _player?.soundEnabled ?? true;
  bool get _hapticOn => _player?.hapticEnabled ?? true;
  bool get _musicOn => _player?.musicEnabled ?? true;

  Future<void> _safePlay(String asset, {double volume = 0.7}) async {
    if (!_soundOn) return;
    try {
      await _sfxPlayer.stop();
      await _sfxPlayer.play(AssetSource(asset), volume: volume);
    } catch (_) {/* asset yoksa sessizce yut */}
  }

  // SFX
  Future<void> place() => _safePlay('sounds/place.mp3', volume: 0.55);
  Future<void> clear() => _safePlay('sounds/clear.mp3', volume: 0.85);
  Future<void> combo() => _safePlay('sounds/combo.mp3', volume: 0.9);
  Future<void> coin()  => _safePlay('sounds/coin.mp3', volume: 0.7);
  Future<void> tap()   => _safePlay('sounds/tap.mp3', volume: 0.4);
  Future<void> error() => _safePlay('sounds/error.mp3', volume: 0.5);
  Future<void> gameOver() => _safePlay('sounds/gameover.mp3', volume: 0.7);
  Future<void> victory()  => _safePlay('sounds/victory.mp3', volume: 0.85);

  // BGM
  Future<void> startBgm() async {
    if (!_musicOn || _bgmStarted) return;
    try {
      await _bgPlayer.play(AssetSource('sounds/bgm.mp3'), volume: 0.25);
      _bgmStarted = true;
    } catch (_) {/* yoksa sessiz */}
  }

  Future<void> stopBgm() async {
    try { await _bgPlayer.stop(); } catch (_) {}
    _bgmStarted = false;
  }

  // Haptic
  Future<void> hapticLight()  async { if (_hapticOn) await HapticFeedback.lightImpact(); }
  Future<void> hapticMedium() async { if (_hapticOn) await HapticFeedback.mediumImpact(); }
  Future<void> hapticHeavy()  async { if (_hapticOn) await HapticFeedback.heavyImpact(); }
  Future<void> hapticSelect() async { if (_hapticOn) await HapticFeedback.selectionClick(); }

  void dispose() {
    _sfxPlayer.dispose();
    _bgPlayer.dispose();
  }
}
