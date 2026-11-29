import 'models.dart';

abstract final class Stride {
  static const double defaultMeters = 0.75;

  /// Длина шага при ходьбе ≈ 0,415 × рост (раздел 4 ТЗ).
  static double fromHeightCm(double? heightCm) {
    if (heightCm == null || heightCm < 100 || heightCm > 230) {
      return defaultMeters;
    }
    return heightCm / 100 * 0.415;
  }
}

class RouteProgress {
  const RouteProgress({
    required this.worldMeters,
    required this.fraction,
    required this.completed,
    required this.reached,
    required this.next,
    required this.metersToNext,
    required this.stepsToNext,
  });

  /// Пройдено в метрах мира (не больше длины маршрута).
  final double worldMeters;

  /// Доля маршрута 0..1.
  final double fraction;
  final bool completed;

  /// Достигнутые вехи по порядку.
  final List<Milestone> reached;
  final Milestone? next;
  final double metersToNext;
  final int stepsToNext;

  int get reachedCount => reached.length;
}

/// Шаги → прогресс. Чистая функция: вся механика из раздела 4 ТЗ.
RouteProgress computeProgress({
  required WalkRoute route,
  required int steps,
  required double strideMeters,
}) {
  final metersPerStep = strideMeters * route.worldScale;
  final raw = (steps < 0 ? 0 : steps) * metersPerStep;
  final world = raw.clamp(0.0, route.lengthMeters).toDouble();

  final reached = <Milestone>[];
  Milestone? next;
  for (final m in route.milestones) {
    if (m.atMeters <= world) {
      reached.add(m);
    } else {
      next = m;
      break;
    }
  }

  final toNext = next == null ? 0.0 : next.atMeters - world;
  return RouteProgress(
    worldMeters: world,
    fraction: route.lengthMeters == 0 ? 0 : world / route.lengthMeters,
    completed: world >= route.lengthMeters,
    reached: reached,
    next: next,
    metersToNext: toNext,
    stepsToNext: next == null ? 0 : (toNext / metersPerStep).ceil(),
  );
}
