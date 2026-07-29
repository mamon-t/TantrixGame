import 'package:flutter_test/flutter_test.dart';
import 'package:tantrix_game/core/models/hex_position.dart';
import 'package:tantrix_game/core/utils/coordinate_converter.dart';

void main() {
  group('CoordinateConverter', () {
    test('axial → cube → axial round-trip', () {
      const pos = HexPosition(3, -1);
      final cube = CoordinateConverter.axialToCube(pos);
      expect(cube.x + cube.y + cube.z, 0);
      final back = CoordinateConverter.cubeToAxial(cube.x, cube.y, cube.z);
      expect(back, equals(pos));
    });

    test('cube distance = axial distance', () {
      const a = HexPosition(1, 2);
      const b = HexPosition(-1, 0);
      final cubeA = CoordinateConverter.axialToCube(a);
      final cubeB = CoordinateConverter.axialToCube(b);
      expect(CoordinateConverter.cubeDistance(cubeA, cubeB), 4);
    });
  });
}
