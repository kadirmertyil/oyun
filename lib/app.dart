import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/audio_manager.dart';
import 'core/i18n.dart';
import 'core/theme.dart';
import 'models/game_state.dart';
import 'models/player_data.dart';
import 'screens/splash_screen.dart';

class BlockBlastApp extends StatelessWidget {
  const BlockBlastApp({super.key});

  @override
  Widget build(BuildContext context) {
    final playerData = context.watch<PlayerData>();
    final audio = context.read<AudioManager>();

    // Lokalizasyon sync
    I18n.setLocale(playerData.locale);

    return ChangeNotifierProvider(
      create: (_) => GameState(playerData: playerData, audio: audio),
      child: MaterialApp(
        title: 'BlockBlast Mania',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        home: const SplashScreen(),
      ),
    );
  }
}
