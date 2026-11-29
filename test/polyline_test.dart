import 'package:flutter_test/flutter_test.dart';
import 'package:realm_walker/domain/polyline.dart';

void main() {
  final path = PolylinePath(const [Pt(0, 0), Pt(1, 0), Pt(1, 1)]);

  test('общая длина', () => expect(path.totalLength, 2));

  test('pointAt в разных долях', () {
    expect(path.pointAt(0), const Pt(0, 0));
    expect(path.pointAt(0.25), const Pt(0.5, 0));
    expect(path.pointAt(0.5), const Pt(1, 0));
    expect(path.pointAt(0.75), const Pt(1, 0.5));
    expect(path.pointAt(1), const Pt(1, 1));
  });

  test('pointAt ограничивает долю диапазоном 0..1', () {
    expect(path.pointAt(-1), const Pt(0, 0));
    expect(path.pointAt(5), const Pt(1, 1));
  });

  test('slice от начала', () {
    expect(path.slice(0, 0.75), const [Pt(0, 0), Pt(1, 0), Pt(1, 0.5)]);
  });

  test('slice из середины', () {
    expect(path.slice(0.75, 1), const [Pt(1, 0.5), Pt(1, 1)]);
  });
}
