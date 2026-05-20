// ============================================================================
// NEXORA - App Root + Service Scope (lightweight DI without 3rd-party)
// ============================================================================
import 'package:flutter/material.dart';

import 'core/constants.dart';
import 'core/theme.dart';
import 'screens/splash_screen.dart';
import 'services/storage_service.dart';

/// Container for app-wide services.
class AppServices {
  AppServices({required this.storage});
  final StorageService storage;
}

/// InheritedWidget exposing [AppServices] to the widget tree.
class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.services,
    required super.child,
  });

  final AppServices services;

  static AppServices of(BuildContext context, {bool listen = true}) {
    final AppScope? scope = listen
        ? context.dependOnInheritedWidgetOfExactType<AppScope>()
        : context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found in widget tree');
    return scope!.services;
  }

  @override
  bool updateShouldNotify(covariant AppScope oldWidget) =>
      oldWidget.services != services;
}

class NexoraApp extends StatelessWidget {
  const NexoraApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      services: services,
      child: MaterialApp(
        title: GameConstants.gameName,
        debugShowCheckedModeBanner: false,
        theme: NexoraTheme.build(),
        home: const SplashScreen(),
      ),
    );
  }
}
