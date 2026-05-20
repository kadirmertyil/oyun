import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/audio_manager.dart';
import 'models/player_data.dart';
import 'services/ads_service.dart';
import 'services/battle_pass_service.dart';
import 'services/iap_service.dart';
import 'services/leaderboard_service.dart';
import 'services/notification_service.dart';
import 'services/quest_service.dart';
import 'services/storage_service.dart';
import 'services/telemetry_service.dart';
import 'services/tutorial_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Tam ekran
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // Storage (SharedPreferences)
  final storage = StorageService();
  await storage.init();

  // PlayerData
  final playerData = PlayerData(storage: storage);
  await playerData.load();

  // Audio
  final audio = AudioManager();
  await audio.init(playerData);

  // AdMob init
  await MobileAds.instance.initialize();

  // Ads service
  final adsService = AdsService(playerData: playerData);
  await adsService.init();

  // IAP
  final iapService = IapService(playerData: playerData);
  await iapService.init();

  // Notifications
  final notifService = NotificationService(storage: storage, playerData: playerData);
  await notifService.init();
  await notifService.requestPermission();

  // Quest
  final questService = QuestService(storage: storage, playerData: playerData);

  // Leaderboard
  final leaderboardService = LeaderboardService(storage: storage, playerData: playerData);

  // Battle Pass
  final battlePassService = BattlePassService(playerData: playerData);

  // Tutorial
  final tutorialService = TutorialService(storage: storage);

  // Telemetry
  TelemetryService.instance.track('app_start');

  // Energy tick
  playerData.tickEnergy();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: playerData),
        Provider.value(value: storage),
        Provider.value(value: audio),
        Provider.value(value: adsService),
        Provider.value(value: iapService),
        Provider.value(value: notifService),
        ChangeNotifierProvider.value(value: questService),
        ChangeNotifierProvider.value(value: leaderboardService),
        ChangeNotifierProvider.value(value: battlePassService),
        Provider.value(value: tutorialService),
      ],
      child: const BlockBlastApp(),
    ),
  );
}
