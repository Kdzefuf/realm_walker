import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/strings.dart';
import '../data/progress_store.dart';
import '../data/route_repository.dart';
import '../data/step_source.dart';
import '../domain/models.dart';
import '../domain/progress_calculator.dart';

// ---------- инфраструктура ----------

/// Подменяется в main() после инициализации SharedPreferences.
final sharedPrefsProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPrefsProvider не инициализирован'),
);

final progressStoreProvider =
    Provider<ProgressStore>((ref) => ProgressStore(ref.watch(sharedPrefsProvider)));

final routeRepositoryProvider = Provider<RouteRepository>((ref) => RouteRepository());

final routesProvider = FutureProvider<List<WalkRoute>>(
  (ref) => ref.watch(routeRepositoryProvider).loadAll(),
);

final langProvider = Provider<String>(
  (ref) => ui.PlatformDispatcher.instance.locale.languageCode == 'ru' ? 'ru' : 'en',
);

final stringsProvider = Provider<Strings>((ref) => Strings(ref.watch(langProvider)));

/// На телефоне — Health Connect / HealthKit, на вебе и десктопе или с
/// `--dart-define=FAKE_STEPS=true` — тестовый источник.
final stepSourceProvider = Provider<StepSource>((ref) {
  const forceFake = bool.fromEnvironment('FAKE_STEPS');
  final isPhone = defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;
  if (forceFake || kIsWeb || !isPhone) return FakeStepSource();
  return HealthStepSource();
});

class StepAccessNotifier extends Notifier<StepAccess?> {
  @override
  StepAccess? build() => null;

  void set(StepAccess? value) => state = value;
}

final stepAccessProvider =
    NotifierProvider<StepAccessNotifier, StepAccess?>(StepAccessNotifier.new);

// ---------- профиль ----------

class Profile {
  const Profile({
    required this.onboarded,
    required this.heightCm,
    required this.dailyGoal,
    required this.activeRouteId,
  });

  final bool onboarded;
  final double? heightCm;
  final int dailyGoal;
  final String? activeRouteId;

  double get strideMeters => Stride.fromHeightCm(heightCm);

  Profile copyWith({
    bool? onboarded,
    double? heightCm,
    bool clearHeight = false,
    int? dailyGoal,
    String? activeRouteId,
  }) =>
      Profile(
        onboarded: onboarded ?? this.onboarded,
        heightCm: clearHeight ? null : (heightCm ?? this.heightCm),
        dailyGoal: dailyGoal ?? this.dailyGoal,
        activeRouteId: activeRouteId ?? this.activeRouteId,
      );
}

class ProfileNotifier extends Notifier<Profile> {
  ProgressStore get _store => ref.read(progressStoreProvider);

  @override
  Profile build() {
    final s = ref.read(progressStoreProvider);
    return Profile(
      onboarded: s.onboarded,
      heightCm: s.heightCm,
      dailyGoal: s.dailyGoal,
      activeRouteId: s.activeRouteId,
    );
  }

  Future<void> setHeight(double? cm) async {
    await _store.setHeightCm(cm);
    state = state.copyWith(heightCm: cm, clearHeight: cm == null);
  }

  Future<void> setDailyGoal(int goal) async {
    await _store.setDailyGoal(goal);
    state = state.copyWith(dailyGoal: goal);
  }

  Future<void> completeOnboarding() async {
    await _store.setOnboarded(true);
    state = state.copyWith(onboarded: true);
  }

  /// Переключает маршрут: шаги текущего «консервируются» в банк,
  /// новый начинает копить шаги с этого момента.
  Future<void> selectRoute(String id) async {
    final current = state.activeRouteId;
    if (current == id) return;
    final source = ref.read(stepSourceProvider);
    final now = DateTime.now();

    if (current != null) {
      final ledger = _store.ledger(current);
      var banked = ledger.bankedSteps;
      final start = ledger.segmentStart;
      if (start != null) {
        try {
          banked += await source.totalSteps(start, now);
        } catch (e) {
          // TODO(sync): при ошибке чтения шаги сегмента теряются; на этапе
          // с бэкендом их нужно досинхронизировать.
          debugPrint('bank steps failed: $e');
        }
      }
      await _store.saveLedger(current, Ledger(bankedSteps: banked));
    }

    final target = _store.ledger(id);
    await _store.saveLedger(
        id, Ledger(bankedSteps: target.bankedSteps, segmentStart: now));
    await _store.setActiveRoute(id);
    state = state.copyWith(activeRouteId: id);
  }
}

final profileProvider =
    NotifierProvider<ProfileNotifier, Profile>(ProfileNotifier.new);

// ---------- путешествие ----------

class JourneyState {
  const JourneyState({
    required this.route,
    required this.steps,
    required this.stepsToday,
    required this.progress,
    required this.fromCache,
  });

  final WalkRoute route;
  final int steps;
  final int stepsToday;
  final RouteProgress progress;

  /// Шаги взяты из локального кеша, потому что чтение не удалось.
  final bool fromCache;
}

class JourneyNotifier extends AsyncNotifier<JourneyState?> {
  @override
  Future<JourneyState?> build() {
    ref.watch(profileProvider.select((p) => (p.activeRouteId, p.heightCm)));
    return _load();
  }

  Future<void> refresh() async {
    state = await AsyncValue.guard(_load);
  }

  Future<JourneyState?> _load() async {
    final profile = ref.read(profileProvider);
    final id = profile.activeRouteId;
    if (id == null) return null;

    final routes = await ref.read(routesProvider.future);
    final route = routes.firstWhere((r) => r.id == id);
    final store = ref.read(progressStoreProvider);
    final source = ref.read(stepSourceProvider);
    final now = DateTime.now();

    var ledger = store.ledger(id);
    if (ledger.segmentStart == null) {
      ledger = Ledger(bankedSteps: ledger.bankedSteps, segmentStart: now);
      await store.saveLedger(id, ledger);
    }

    var fromCache = false;
    int steps;
    try {
      steps = ledger.bankedSteps + await source.totalSteps(ledger.segmentStart!, now);
      await store.cacheSteps(id, steps);
    } catch (e) {
      debugPrint('read steps failed: $e');
      steps = store.cachedSteps(id) ?? ledger.bankedSteps;
      fromCache = true;
    }

    var today = 0;
    try {
      today = await source.totalSteps(DateTime(now.year, now.month, now.day), now);
    } catch (_) {}

    return JourneyState(
      route: route,
      steps: steps,
      stepsToday: today,
      progress: computeProgress(
          route: route, steps: steps, strideMeters: profile.strideMeters),
      fromCache: fromCache,
    );
  }
}

final journeyProvider =
    AsyncNotifierProvider<JourneyNotifier, JourneyState?>(JourneyNotifier.new);
