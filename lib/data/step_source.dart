import 'package:flutter/foundation.dart';
import 'package:health/health.dart';

enum StepAccess { granted, denied, unavailable }

/// Источник шагов. Реализации: Health Connect / HealthKit и «поддельный»
/// источник для разработки без телефона.
abstract class StepSource {
  /// Показывает системный запрос разрешений.
  Future<StepAccess> requestAccess();

  /// Сумма шагов за интервал. Системные агрегаторы сами убирают дубли
  /// между источниками (раздел 8.2 ТЗ).
  Future<int> totalSteps(DateTime from, DateTime to);
}

/// Health Connect (Android) и HealthKit (iOS) через пакет `health`.
class HealthStepSource implements StepSource {
  final Health _health = Health();
  bool _configured = false;

  static const _types = [HealthDataType.STEPS];

  Future<void> _ensureConfigured() async {
    if (_configured) return;
    await _health.configure();
    _configured = true;
  }

  @override
  Future<StepAccess> requestAccess() async {
    try {
      await _ensureConfigured();
      final ok = await _health.requestAuthorization(
        _types,
        permissions: const [HealthDataAccess.READ],
      );
      // На iOS результат не говорит, дал ли пользователь доступ на чтение:
      // Apple скрывает это намеренно (раздел 8.1 ТЗ).
      return ok ? StepAccess.granted : StepAccess.denied;
    } catch (e) {
      debugPrint('Health access error: $e');
      return StepAccess.unavailable;
    }
  }

  @override
  Future<int> totalSteps(DateTime from, DateTime to) async {
    await _ensureConfigured();
    // В разных версиях пакета метод возвращает int или int?.
    final Object total = await _health.getTotalStepsInInterval(from, to);
    return (total as num?)?.toInt() ?? 0;
  }
}

/// Источник для разработки: шаги добавляются кнопками в настройках.
class FakeStepSource implements StepSource {
  final List<({DateTime at, int steps})> _events = [];

  void addSteps(int steps) => _events.add((at: DateTime.now(), steps: steps));

  @override
  Future<StepAccess> requestAccess() async => StepAccess.granted;

  @override
  Future<int> totalSteps(DateTime from, DateTime to) async {
    var sum = 0;
    for (final e in _events) {
      if (!e.at.isBefore(from) && !e.at.isAfter(to)) sum += e.steps;
    }
    return sum;
  }
}
