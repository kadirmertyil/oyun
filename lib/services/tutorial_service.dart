import 'package:flutter/foundation.dart';

import '../core/constants.dart';
import 'storage_service.dart';

/// Tutorial durumu.
class TutorialService extends ChangeNotifier {
  TutorialService({required this.storage});
  final StorageService storage;

  bool get isCompleted => storage.getBool(GameConstants.tutorialKey);

  Future<void> markCompleted() async {
    await storage.setBool(GameConstants.tutorialKey, true);
    notifyListeners();
  }

  Future<void> reset() async {
    await storage.setBool(GameConstants.tutorialKey, false);
    notifyListeners();
  }
}
