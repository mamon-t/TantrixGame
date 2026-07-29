import 'hex_position.dart';
import 'tile.dart';
import 'line_color.dart';

/// Фишка, размещённая на игровом поле.
class BoardTile {
  final Tile tile;
  final HexPosition position;
  final int rotation; // 0-5, по часовой стрелке

  const BoardTile({
    required this.tile,
    required this.position,
    required this.rotation,
  });

  /// Цвет ребра на стороне [direction] (0-5) с учётом поворота.
  //LineColor edgeColor(int direction) => tile.edgeAt(direction, rotation);

  /// Цвет ребра на стороне [direction] (0-5) с учётом поворота.
  /// Для flat-top гексагона направления соседей и рёбра не совпадают!

  LineColor edgeColor(int direction) {
    // Правильный маппинг: направление → ребро
    // Направление 0 (вправо) → ребро 3 (низ)
    // Направление 1 (вниз-вправо) → ребро 4 (низ-лево)
    // Направление 2 (вниз-влево) → ребро 5 (верх-лево)
    // Направление 3 (влево) → ребро 0 (верх)
    // Направление 4 (вверх-влево) → ребро 1 (верх-право)
    // Направление 5 (вверх-вправо) → ребро 2 (низ-право)
    //const directionToEdge = [3, 4, 5, 0, 1, 2];
    const directionToEdge = [2, 3, 4, 5, 0, 1];

    final edgeIndex = directionToEdge[direction];
    return tile.edgeAt(edgeIndex, rotation);
  }

  /// Новая копия с другим поворотом.
  BoardTile withRotation(int newRotation) =>
      BoardTile(tile: tile, position: position, rotation: newRotation % 6);

  /// Новая копия с другой позицией.
  BoardTile withPosition(HexPosition newPosition) =>
      BoardTile(tile: tile, position: newPosition, rotation: rotation);

  Map<String, dynamic> toJson() => {
    'tileNumber': tile.number,
    'q': position.q,
    'r': position.r,
    'rotation': rotation,
  };

  @override
  String toString() => 'BoardTile(#${tile.number} at $position rot=$rotation)';
}
