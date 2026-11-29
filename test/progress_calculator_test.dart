import 'package:flutter_test/flutter_test.dart';
import 'package:realm_walker/domain/models.dart';
import 'package:realm_walker/domain/polyline.dart';
import 'package:realm_walker/domain/progress_calculator.dart';

WalkRoute _route({double scale = 1.0}) => WalkRoute(
      id: 't',
      worldId: 'w',
      category: ContentCategory.original,
      title: const LocalizedText(ru: 'т', en: 't'),
      tagline: const LocalizedText(ru: 'т', en: 't'),
      lengthMeters: 10000,
      worldScale: scale,
      milestones: const [
        Milestone(
            id: 'end',
            atMeters: 10000,
            title: LocalizedText(ru: 'к', en: 'e'),
            story: LocalizedText(ru: 'к', en: 'e')),
        Milestone(
            id: 'start',
            atMeters: 0,
            title: LocalizedText(ru: 'н', en: 's'),
            story: LocalizedText(ru: 'н', en: 's')),
        Milestone(
            id: 'mid',
            atMeters: 4000,
            title: LocalizedText(ru: 'с', en: 'm'),
            story: LocalizedText(ru: 'с', en: 'm')),
      ],
      path: PolylinePath(const [Pt(0, 0), Pt(1, 1)]),
    );

void main() {
  group('Stride', () {
    test('по росту 175 см', () {
      expect(Stride.fromHeightCm(175), closeTo(0.72625, 1e-9));
    });
    test('без роста или с нереальным ростом — 0,75 м', () {
      expect(Stride.fromHeightCm(null), 0.75);
      expect(Stride.fromHeightCm(50), 0.75);
      expect(Stride.fromHeightCm(300), 0.75);
    });
  });

  group('computeProgress', () {
    test('5000 шагов по 0,75 м = 3750 м, первая веха открыта', () {
      final p = computeProgress(route: _route(), steps: 5000, strideMeters: 0.75);
      expect(p.worldMeters, 3750);
      expect(p.fraction, closeTo(0.375, 1e-9));
      expect(p.reachedCount, 1);
      expect(p.next!.id, 'mid');
      expect(p.metersToNext, 250);
      expect(p.stepsToNext, 334);
      expect(p.completed, isFalse);
    });

    test('веха открывается ровно на границе', () {
      final p = computeProgress(route: _route(), steps: 5334, strideMeters: 0.75);
      expect(p.reached.map((m) => m.id), ['start', 'mid']);
    });

    test('0 шагов: стартовая веха уже открыта', () {
      final p = computeProgress(route: _route(), steps: 0, strideMeters: 0.75);
      expect(p.reachedCount, 1);
      expect(p.fraction, 0);
    });

    test('сжатие ×4 и ограничение длиной маршрута', () {
      final p =
          computeProgress(route: _route(scale: 4), steps: 5000, strideMeters: 0.75);
      expect(p.worldMeters, 10000);
      expect(p.completed, isTrue);
      expect(p.next, isNull);
      expect(p.reachedCount, 3);
    });

    test('сжатие ×4 пересчитывает шаги до вехи', () {
      final p =
          computeProgress(route: _route(scale: 4), steps: 1000, strideMeters: 0.75);
      expect(p.worldMeters, 3000);
      expect(p.stepsToNext, 334);
    });

    test('отрицательные шаги не ломают расчёт', () {
      final p = computeProgress(route: _route(), steps: -10, strideMeters: 0.75);
      expect(p.worldMeters, 0);
    });
  });
}
