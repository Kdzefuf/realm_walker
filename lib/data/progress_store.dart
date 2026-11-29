import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Учёт шагов по маршруту.
/// Шаги маршрута = [bankedSteps] (накоплено за прошлые периоды)
/// + шаги с [segmentStart] до текущего момента (если маршрут активен).
/// Так маршрут копит шаги только пока он выбран.
class Ledger {
  const Ledger({this.bankedSteps = 0, this.segmentStart});

  final int bankedSteps;
  final DateTime? segmentStart;

  Map<String, dynamic> toJson() => {
        'banked': bankedSteps,
        'segmentStart': segmentStart?.toIso8601String(),
      };

  factory Ledger.fromJson(Map<String, dynamic> json) => Ledger(
        bankedSteps: json['banked'] as int? ?? 0,
        segmentStart: json['segmentStart'] == null
            ? null
            : DateTime.parse(json['segmentStart'] as String),
      );
}

/// Локальное хранилище MVP (SharedPreferences). На этапе с бэкендом
/// источником истины станет сервер, а это — офлайн-кеш.
class ProgressStore {
  ProgressStore(this._prefs);

  final SharedPreferences _prefs;

  bool get onboarded => _prefs.getBool('onboarded') ?? false;
  Future<void> setOnboarded(bool v) => _prefs.setBool('onboarded', v);

  double? get heightCm => _prefs.getDouble('height_cm');
  Future<void> setHeightCm(double? v) => v == null
      ? _prefs.remove('height_cm')
      : _prefs.setDouble('height_cm', v);

  int get dailyGoal => _prefs.getInt('daily_goal') ?? 8000;
  Future<void> setDailyGoal(int v) => _prefs.setInt('daily_goal', v);

  String? get activeRouteId => _prefs.getString('active_route');
  Future<void> setActiveRoute(String id) => _prefs.setString('active_route', id);

  Ledger ledger(String routeId) {
    final raw = _prefs.getString('ledger_$routeId');
    if (raw == null) return const Ledger();
    return Ledger.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveLedger(String routeId, Ledger ledger) =>
      _prefs.setString('ledger_$routeId', jsonEncode(ledger.toJson()));

  int seenMilestones(String routeId) => _prefs.getInt('seen_$routeId') ?? 0;
  Future<void> setSeenMilestones(String routeId, int n) =>
      _prefs.setInt('seen_$routeId', n);

  int? cachedSteps(String routeId) => _prefs.getInt('cache_steps_$routeId');
  Future<void> cacheSteps(String routeId, int steps) =>
      _prefs.setInt('cache_steps_$routeId', steps);
}
