import 'package:flutter/foundation.dart';

/// Anonim telemetri — gerçek bir analytics yerleştirildiğinde buradan çağırılır.
/// Şimdilik sadece debug logger.
class TelemetryService {
  TelemetryService._();
  static final TelemetryService instance = TelemetryService._();

  final List<Map<String, dynamic>> _events = [];

  List<Map<String, dynamic>> get recentEvents => List.unmodifiable(_events);

  void track(String name, {Map<String, dynamic>? params}) {
    final evt = {
      'name': name,
      'ts': DateTime.now().millisecondsSinceEpoch,
      ...?params,
    };
    _events.add(evt);
    if (_events.length > 200) _events.removeAt(0);
    if (kDebugMode) debugPrint('[telemetry] $evt');
  }

  void screenView(String screen) => track('screen_view', params: {'screen': screen});
  void purchase(String productId, {String? currency, num? value}) =>
      track('purchase', params: {'product_id': productId, 'currency': currency, 'value': value});
  void adImpression(String type) => track('ad_impression', params: {'type': type});
  void adReward(String type, {num? value}) => track('ad_reward', params: {'type': type, 'value': value});
  void levelStart(int levelId) => track('level_start', params: {'level': levelId});
  void levelComplete(int levelId, {int? stars}) =>
      track('level_complete', params: {'level': levelId, 'stars': stars});
  void levelFail(int levelId) => track('level_fail', params: {'level': levelId});
  void gameOver(int score) => track('game_over', params: {'score': score});
}
