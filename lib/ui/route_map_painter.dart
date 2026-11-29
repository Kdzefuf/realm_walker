import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/theme.dart';
import '../domain/models.dart';
import '../domain/polyline.dart';
import '../domain/progress_calculator.dart';

/// Карта маршрута. Главный элемент — тропа, которая зажигается по мере
/// прохождения. Впереди путь едва виден, как в тумане.
/// В MVP карта процедурная; позже заменяется иллюстрированной картой мира.
class RouteMapPainter extends CustomPainter {
  RouteMapPainter({
    required this.route,
    required this.progress,
    required this.language,
    required this.bottomInset,
  });

  final WalkRoute route;
  final RouteProgress progress;
  final String language;
  final double bottomInset;

  @override
  void paint(Canvas canvas, Size size) {
    final area = Rect.fromLTRB(
      size.width * 0.10,
      size.height * 0.18,
      size.width * 0.90,
      math.max(size.height * 0.30, size.height - bottomInset - 24),
    );
    Offset toCanvas(Pt p) =>
        Offset(area.left + p.x * area.width, area.top + p.y * area.height);

    final full = Offset.zero & size;
    canvas.drawRect(
      full,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0.3, -0.4),
          radius: 1.2,
          colors: [RwColors.water, RwColors.fjord],
        ).createShader(full),
    );

    final f = progress.fraction;
    final ahead = _pathOf(route.path.slice(f, 1).map(toCanvas).toList());
    final walkedPts = route.path.slice(0, f).map(toCanvas).toList();
    final walked = _pathOf(walkedPts);

    // Путь впереди — пунктир в тумане.
    _drawDashed(
      canvas,
      ahead,
      Paint()
        ..color = RwColors.fog
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
      dash: 9,
      gap: 9,
    );

    // Пройденный путь — свечение и тёплая линия.
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      walked,
      stroke
        ..color = RwColors.lanternGlow
        ..strokeWidth = 14
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
    );
    canvas.drawPath(
      walked,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = RwColors.lantern
        ..strokeWidth = 4,
    );

    // Вехи.
    for (final m in route.milestones) {
      final pos = toCanvas(route.path.pointAt(m.atMeters / route.lengthMeters));
      final reached = m.atMeters <= progress.worldMeters;
      canvas.drawCircle(pos, 6, Paint()..color = RwColors.fjord);
      canvas.drawCircle(
        pos,
        5,
        Paint()
          ..color = reached ? RwColors.lantern : RwColors.dim
          ..style = reached ? PaintingStyle.fill : PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }

    // Подпись ближайшей вехи.
    final next = progress.next;
    if (next != null) {
      final pos =
          toCanvas(route.path.pointAt(next.atMeters / route.lengthMeters));
      _label(canvas, next.title.resolve(language), pos, size);
    }

    // Герой: кольцо и огонёк.
    final hero = toCanvas(route.path.pointAt(f));
    canvas.drawCircle(hero, 12, Paint()..color = RwColors.fjord);
    canvas.drawCircle(
      hero,
      11,
      Paint()
        ..color = RwColors.mist
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.drawCircle(hero, 5, Paint()..color = RwColors.lantern);
  }

  Path _pathOf(List<Offset> pts) {
    final path = Path();
    if (pts.length < 2) return path;
    path.moveTo(pts.first.dx, pts.first.dy);
    for (final p in pts.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    return path;
  }

  void _drawDashed(Canvas canvas, Path path, Paint paint,
      {required double dash, required double gap}) {
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        final end = math.min(d + dash, metric.length);
        canvas.drawPath(metric.extractPath(d, end), paint);
        d += dash + gap;
      }
    }
  }

  void _label(Canvas canvas, String text, Offset anchor, Size size) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: GoogleFonts.alegreya(
          fontSize: 15,
          fontStyle: FontStyle.italic,
          color: RwColors.mist,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 2,
      ellipsis: '…',
    )..layout(maxWidth: 150);
    final dx =
        (anchor.dx + 12).clamp(8.0, size.width - tp.width - 8).toDouble();
    final dy = (anchor.dy - tp.height - 8).clamp(8.0, size.height).toDouble();
    tp.paint(canvas, Offset(dx, dy));
  }

  @override
  bool shouldRepaint(RouteMapPainter old) =>
      old.progress != progress ||
      old.route != route ||
      old.language != language ||
      old.bottomInset != bottomInset;
}
