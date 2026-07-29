import 'line_color.dart';

/// Игровая фишка Тантрикса.
///
/// Рёбра нумеруются 0-5 по часовой стрелке, начиная с верхнего:
///
///       0
///    5     1
///    4     2
///       3
///
class Tile {
  final int number;
  final TileNumberColor numberColor;
  final String scheme; // e.g. "abbcca"
  final List<LineColor> edges; // 6 рёбер, [0..5]
  final String assetPath;

  const Tile({
    required this.number,
    required this.numberColor,
    required this.scheme,
    required this.edges,
    required this.assetPath,
  });

  /// Цвет ребра с учётом поворота.
  /// [rotation] — количество поворотов по часовой стрелке (0-5).
  LineColor edgeAt(int edgeIndex, int rotation) {
    // При повороте фишки на [rotation] шагов по часовой,
    // ребро, которое было на позиции (edgeIndex - rotation),
    // теперь находится на позиции edgeIndex.
    final originalIndex = (edgeIndex - rotation) % 6;
    return edges[originalIndex < 0 ? originalIndex + 6 : originalIndex];
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Tile && number == other.number;

  @override
  int get hashCode => number.hashCode;

  @override
  String toString() => 'Tile(#$number, $scheme)';
}
