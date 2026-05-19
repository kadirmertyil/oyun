import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/audio_manager.dart';
import 'models/game_state.dart';
import 'models/player_data.dart';
import 'services/ads_service.dart';
import 'services/iap_service.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Hata yakalama – crash hedefimiz: 0
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    debugPrint('FlutterError: ${details.exceptionAsString()}');
  };

  // Sadece dikey
  await SystemChrome.setPreferredOrientations(<DeviceOrientation>[
    DeviceOrientation.portraitUp,
  ]);

  await SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.edgeToEdge,
  );

  // Storage init
  final storage = StorageService();
  await storage.init();

  // Player data + game state
  final playerData = PlayerData(storage: storage);
  await playerData.load();

  // Ads & IAP
  final adsService = AdsService(playerData: playerData);
  unawaited(MobileAds.instance.initialize().then((_) => adsService.preload()));

  final iapService = IapService(playerData: playerData);
  unawaited(iapService.init());

  // Audio
  final audio = AudioManager();
  unawaited(audio.init(playerData));

  runZonedGuarded(() {
    runApp(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<PlayerData>.value(value: playerData),
          ChangeNotifierProvider<GameState>(
            create: (_) => GameState(playerData: playerData, audio: audio),
          ),
          Provider<AdsService>.value(value: adsService),
          Provider<IapService>.value(value: iapService),
          Provider<AudioManager>.value(value: audio),
          Provider<StorageService>.value(value: storage),
        ],
        child: const BlockBlastApp(),
      ),
    );
  }, (error, stack) {
    debugPrint('Uncaught error: $error\n$stack');
  });
}
