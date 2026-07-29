import 'package:flutter_test/flutter_test.dart';
import 'package:tantrix_game/core/models/hex_position.dart';
import 'package:tantrix_game/core/utils/hex_math.dart';

void main() {
  group('HexPosition', () {
    test('соседи вычисляются корректно', () {
      const center = HexPosition(0, 0);
      final neighbors = center.neighbors;
      expect(neighbors.length, 6);
      expect(neighbors[0], const HexPosition(1, 0));
      expect(neighbors[1], const HexPosition(0, 1));
      expect(neighbors[2], const HexPosition(-1, 1));
      expect(neighbors[3], const HexPosition(-1, 0));
      expect(neighbors[4], const HexPosition(0, -1));
      expect(neighbors[5], const HexPosition(1, -1));
    });

    test('противоположное направление', () {
      expect(HexPosition.oppositeDirection(0), 3);
      expect(HexPosition.oppositeDirection(1), 4);
      expect(HexPosition.oppositeDirection(2), 5);
    });

    test('равенство и hashCode', () {
      const a = HexPosition(2, 3);
      const b = HexPosition(2, 3);
      const c = HexPosition(3, 2);
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
    });

    test('сериализация JSON', () {
      const pos = HexPosition(5, -3);
      final json = pos.toJson();
      final restored = HexPosition.fromJson(json);
      expect(restored, equals(pos));
    });
  });

  group('HexMath', () {
    test('расстояние между одинаковыми позициями = 0', () {
      const a = HexPosition(3, -2);
      expect(HexMath.distance(a, a), 0);
    });

    test('расстояние между соседями = 1', () {
      const a = HexPosition(0, 0);
      for (final n in a.neighbors) {
        expect(HexMath.distance(a, n), 1);
      }
    });

    test('расстояние (2, -1) → (0, 1) = 3', () {
      expect(
        HexMath.distance(const HexPosition(2, -1), const HexPosition(0, 1)),
        2,
      );
    });

    test('directionBetween для соседей', () {
      const center = HexPosition(0, 0);
      for (var i = 0; i < 6; i++) {
        final neighbor = center.neighbor(i);
        expect(HexMath.directionBetween(center, neighbor), i);
      }
    });

    test('directionBetween для не-соседей = -1', () {
      expect(
        HexMath.directionBetween(
          const HexPosition(0, 0),
          const HexPosition(2, 0),
        ),
        -1,
      );
    });
  });
}
