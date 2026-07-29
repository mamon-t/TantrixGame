import '../models/hex_position.dart';

/// Конвертер между axial (q, r) и cube (x, y, z) координатами.
///
/// Cube: x + y + z = 0
/// Axial: q = x, r = z
class CoordinateConverter {
  CoordinateConverter._();

  /// Axial → Cube
  static ({int x, int y, int z}) axialToCube(HexPosition pos) {
    final x = pos.q;
    final z = pos.r;
    final y = -x - z;
    return (x: x, y: y, z: z);
  }

  /// Cube → Axial
  static HexPosition cubeToAxial(int x, int y, int z) {
    assert(x + y + z == 0, 'Cube coords must sum to 0');
    return HexPosition(x, z);
  }

  /// Расстояние через cube coordinates
  static int cubeDistance(
      ({int x, int y, int z}) a, ({int x, int y, int z}) b) {
    return ((a.x - b.x).abs() +
            (a.y - b.y).abs() +
            (a.z - b.z).abs()) ~/
        2;
  }

  /// Линейная интерполяция между двумя cube-позициями
  static List<({int x, int y, int z})> cubeLine(
      ({int x, int y, int z}) a, ({int x, int y, int z}) b) {
    final n = cubeDistance(a, b);
    if (n == 0) return [a];

    final results = <({int x, int y, int z})>[];
    for (var i = 0; i <= n; i++) {
      final t = i / n;
      final x = _lerp(a.x.toDouble(), b.x.toDouble(), t).round();
      final y = _lerp(a.y.toDouble(), b.y.toDouble(), t).round();
      final z = _lerp(a.z.toDouble(), b.z.toDouble(), t).round();
      results.add((x: x, y: y, z: z));
    }
    return results;
  }

  static double _lerp(double a, double b, double t) => a + (b - a) * t;
}