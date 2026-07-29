import '../models/hex_position.dart';

/// Математика гексагональной сетки (axial coordinates).
class HexMath {
  HexMath._();

  /// Расстояние между двумя позициями (через cube coordinates).
  static int distance(HexPosition a, HexPosition b) {
    final dq = a.q - b.q;
    final dr = a.r - b.r;
    final ds = (-a.q - a.r) - (-b.q - b.r);
    return (dq.abs() + dr.abs() + ds.abs()) ~/ 2;
  }

  /// Все позиции в радиусе [radius] от [center].
  static List<HexPosition> ring(HexPosition center, int radius) {
    if (radius == 0) return [center];

    final results = <HexPosition>[];
    var pos = center + HexPosition.directions[4] * radius;
    for (var i = 0; i < 6; i++) {
      for (var j = 0; j < radius; j++) {
        results.add(pos);
        pos = pos.neighbor(i);
      }
    }
    return results;
  }

  /// Все позиции в пределах радиуса (включая внутренние кольца).
  static List<HexPosition> spiral(HexPosition center, int radius) {
    final results = <HexPosition>[center];
    for (var i = 1; i <= radius; i++) {
      results.addAll(ring(center, i));
    }
    return results;
  }

  /// Направление от [from] к [to] (0-5), если они соседи.
  /// Возвращает -1, если не соседи.
  static int directionBetween(HexPosition from, HexPosition to) {
    final diff = to - from;
    for (var i = 0; i < 6; i++) {
      if (HexPosition.directions[i] == diff) return i;
    }
    return -1;
  }

  /// Пиксельные координаты центра гексагона (flat-top).
  /// [size] — радиус гексагона (расстояние от центра до вершины).
  static ({double x, double y}) toPixel(HexPosition pos, double size) {
    final x = size * (3 / 2 * pos.q);
    final y = size * (sqrt3 / 2 * pos.q + sqrt3 * pos.r);
    return (x: x, y: y);
  }

  /// Ближайшая гексагональная позиция к пиксельным координатам.
  static HexPosition fromPixel(double px, double py, double size) {
    final q = (2 / 3 * px) / size;
    final r = (-1 / 3 * px + sqrt3 / 3 * py) / size;
    return _axialRound(q, r);
  }

  static const double sqrt3 = 1.7320508075688772;

  static HexPosition _axialRound(double q, double r) {
    final s = -q - r;
    var rq = q.round();
    var rr = r.round();
    final rs = s.round();

    final qDiff = (rq - q).abs();
    final rDiff = (rr - r).abs();
    final sDiff = (rs - s).abs();

    if (qDiff > rDiff && qDiff > sDiff) {
      rq = -rr - rs;
    } else if (rDiff > sDiff) {
      rr = -rq - rs;
    }
    return HexPosition(rq, rr);
  }

}

/// Расширение для умножения HexPosition на скаляр
extension HexPositionScale on HexPosition {
  HexPosition operator *(int scalar) => HexPosition(q * scalar, r * scalar);
}
