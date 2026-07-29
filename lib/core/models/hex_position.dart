/// Axial coordinates (q, r) для гексагональной сетки.
///
/// Направления соседей (flat-top hexagon):
///   0: (1, 0)   — вправо
///   1: (0, 1)   — вниз-вправо
///   2: (-1, 1)  — вниз-влево
///   3: (-1, 0)  — влево
///   4: (0, -1)  — вверх-влево
///   5: (1, -1)  — вверх-вправо
class HexPosition {
  final int q;
  final int r;

  const HexPosition(this.q, this.r);

  /// 6 направлений для flat-top гексагона (axial)
  static const List<HexPosition> directions = [
    HexPosition(1, 0),
    HexPosition(0, 1),
    HexPosition(-1, 1),
    HexPosition(-1, 0),
    HexPosition(0, -1),
    HexPosition(1, -1),
  ];

  /// Сосед в заданном направлении (0-5)
  HexPosition neighbor(int direction) {
    final d = directions[direction];
    return HexPosition(q + d.q, r + d.r);
  }

  /// Все 6 соседей
  List<HexPosition> get neighbors =>
      List.generate(6, (i) => neighbor(i));

  /// Противоположное направление
  static int oppositeDirection(int dir) => (dir + 3) % 6;

  HexPosition operator +(HexPosition other) =>
      HexPosition(q + other.q, r + other.r);

  HexPosition operator -(HexPosition other) =>
      HexPosition(q - other.q, r - other.r);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HexPosition && q == other.q && r == other.r;

  @override
  int get hashCode => Object.hash(q, r);

  @override
  String toString() => 'Hex($q, $r)';

  /// Сериализация
  Map<String, int> toJson() => {'q': q, 'r': r};
  factory HexPosition.fromJson(Map<String, dynamic> json) =>
      HexPosition(json['q'] as int, json['r'] as int);
}