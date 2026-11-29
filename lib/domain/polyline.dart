import 'dart:math' as math;

/// Точка в нормализованных координатах карты (0..1 по обеим осям).
class Pt {
  const Pt(this.x, this.y);
  final double x;
  final double y;

  @override
  bool operator ==(Object other) =>
      other is Pt && (other.x - x).abs() < 1e-9 && (other.y - y).abs() < 1e-9;

  @override
  int get hashCode => Object.hash(x.roundToDouble(), y.roundToDouble());

  @override
  String toString() => 'Pt($x, $y)';
}

/// Ломаная линия маршрута. Позиция героя задаётся долей длины (0..1).
class PolylinePath {
  PolylinePath(List<Pt> pts)
      : assert(pts.length >= 2, 'Маршрут должен содержать минимум 2 точки'),
        points = List.unmodifiable(pts),
        _cumulative = _buildCumulative(pts);

  final List<Pt> points;
  final List<double> _cumulative;

  double get totalLength => _cumulative.last;

  static List<double> _buildCumulative(List<Pt> pts) {
    final out = <double>[0];
    for (var i = 1; i < pts.length; i++) {
      out.add(out.last + _dist(pts[i - 1], pts[i]));
    }
    return out;
  }

  static double _dist(Pt a, Pt b) {
    final dx = b.x - a.x;
    final dy = b.y - a.y;
    return math.sqrt(dx * dx + dy * dy);
  }

  Pt _pointAtLength(double length) {
    if (totalLength == 0) return points.first;
    final len = length.clamp(0.0, totalLength).toDouble();
    for (var i = 1; i < points.length; i++) {
      if (len <= _cumulative[i]) {
        final seg = _cumulative[i] - _cumulative[i - 1];
        final t = seg == 0 ? 0.0 : (len - _cumulative[i - 1]) / seg;
        final a = points[i - 1];
        final b = points[i];
        return Pt(a.x + (b.x - a.x) * t, a.y + (b.y - a.y) * t);
      }
    }
    return points.last;
  }

  /// Точка на доле [fraction] длины маршрута.
  Pt pointAt(double fraction) =>
      _pointAtLength(fraction.clamp(0.0, 1.0).toDouble() * totalLength);

  /// Часть маршрута между долями [from] и [to] (включительно).
  List<Pt> slice(double from, double to) {
    final a = from.clamp(0.0, 1.0).toDouble() * totalLength;
    final b = to.clamp(0.0, 1.0).toDouble() * totalLength;
    final out = <Pt>[_pointAtLength(a)];
    for (var i = 0; i < points.length; i++) {
      if (_cumulative[i] > a && _cumulative[i] < b) out.add(points[i]);
    }
    out.add(_pointAtLength(b));
    return out;
  }
}
