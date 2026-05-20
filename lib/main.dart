// ============================================================================
// NEXORA - Entry point
// ============================================================================
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Catch framework errors but never silently swallow them in debug builds.
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
  };

  // Portrait only.
  await SystemChrome.setPreferredOrientations(<DeviceOrientation>[
    DeviceOrientation.portraitUp,
  ]);

  // Edge-to-edge with translucent system bars (cosmic look).
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    systemNavigationBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  final StorageService storage = await StorageService.create();

  runZonedGuarded(() {
    runApp(NexoraApp(services: AppServices(storage: storage)));
  }, (Object error, StackTrace stack) {
    debugPrint('Uncaught zone error: $error');
    debugPrint(stack.toString());
  });
}
