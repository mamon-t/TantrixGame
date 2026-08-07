import 'package:flutter_test/flutter_test.dart';
import 'package:tantrix_game/core/models/board_tile.dart';
import 'package:tantrix_game/core/models/hex_position.dart';
import 'package:tantrix_game/core/models/line_color.dart';
import 'package:tantrix_game/core/models/tile.dart';
import 'package:tantrix_game/features/validators/placement_validator.dart';

Tile _tile(int number, String scheme) {
  return Tile(
    number: number,
    numberColor: TileNumberColor.white,
    scheme: scheme,
    edges: List.generate(6, (i) => LineColor.fromChar(scheme[i])),
    assetPath: 'images/tile_$number.png',
  );
}

/// Поле с нишей в (0,0): три фишки вокруг, у каждой красное ребро к (0,0).
Map<HexPosition, BoardTile> _boardWithNiche() {
  return {
    const HexPosition(1, 0): BoardTile(
      tile: _tile(101, 'BBBBBR'),
      position: const HexPosition(1, 0),
      rotation: 0,
    ),
    const HexPosition(0, 1): BoardTile(
      tile: _tile(102, 'RBBBBB'),
      position: const HexPosition(0, 1),
      rotation: 0,
    ),
    const HexPosition(-1, 1): BoardTile(
      tile: _tile(103, 'BRBBBB'),
      position: const HexPosition(-1, 1),
      rotation: 0,
    ),
  };
}

void main() {
  test('forcedSpacesForTile: фишка, подходящая к нише, принуждается к ней',
      () {
    final board = _boardWithNiche();
    expect(PlacementValidator.findNiches(board), contains(const HexPosition(0, 0)));

    // Рёбра 2,3,4 красные — фишка закрывает нишу (0,0).
    final fitting = _tile(100, 'BBRRRB');
    final forced = PlacementValidator.forcedSpacesForTile(
      tile: fitting,
      board: board,
    );
    expect(forced, {const HexPosition(0, 0)},
        reason: 'Подходящая фишка должна быть принуждена к нише');
  });

  test('forcedSpacesForTile: не подходящая фишка даёт пустое множество', () {
    final board = _boardWithNiche();
    // Ни одного красного ребра — в нишу не влезает, значит свободный ход.
    final notFitting = _tile(200, 'YYYYYY');
    final forced = PlacementValidator.forcedSpacesForTile(
      tile: notFitting,
      board: board,
    );
    expect(forced, isEmpty,
        reason: 'Не подходящая фишка не должна принуждаться — возможен свободный ход');
  });

  test('forcedSpacesForTile: без ниш множество пустое', () {
    final board = <HexPosition, BoardTile>{
      const HexPosition(0, 0): BoardTile(
        tile: _tile(1, 'YYYYYY'),
        position: const HexPosition(0, 0),
        rotation: 0,
      ),
    };
    expect(PlacementValidator.findNiches(board), isEmpty);
    expect(
      PlacementValidator.forcedSpacesForTile(
        tile: _tile(2, 'YYYYYY'),
        board: board,
      ),
      isEmpty,
    );
  });
}