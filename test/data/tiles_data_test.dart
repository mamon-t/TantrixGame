import 'package:flutter_test/flutter_test.dart';
import 'package:tantrix_game/data/tiles_data.dart';

void main() {
  group('TilesData', () {
    test('всего 56 фишек', () {
      expect(TilesData.allTiles.length, 56);
    });

    test('номера от 1 до 56 (без 57-64)', () {
      final numbers = TilesData.allTiles.map((t) => t.number).toSet();
      for (var i = 1; i <= 56; i++) {
        expect(numbers.contains(i), isTrue, reason: 'Нет фишки #$i');
      }
      for (var i = 57; i <= 64; i++) {
        expect(numbers.contains(i), isFalse, reason: 'Фишка #$i не должна быть');
      }
    });

    test('у каждой фишки ровно 6 рёбер', () {
      for (final tile in TilesData.allTiles) {
        expect(tile.edges.length, 6, reason: 'Tile #${tile.number}');
      }
    });

    test('getByNumber возвращает правильную фишку', () {
      final t = TilesData.getByNumber(14);
      expect(t.number, 14);
      expect(t.scheme, 'baaccb');
    });
  });
}