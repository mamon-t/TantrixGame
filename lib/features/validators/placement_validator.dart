import '../../../core/models/board_tile.dart';
import '../../../core/models/hex_position.dart';
import '../../../core/models/line_color.dart';
import '../../../core/models/tile.dart';

/// Валидатор размещения фишки на поле
class PlacementValidator {
  static bool validateGoldenRule({
    required BoardTile newTile,
    required Map<HexPosition, BoardTile> board,
  }) {
    final position = newTile.position;

    for (int direction = 0; direction < 6; direction++) {
      final neighborPos = position.neighbor(direction);

      if (board.containsKey(neighborPos)) {
        final neighbor = board[neighborPos]!;

        final newTileColor = newTile.edgeColor(direction);
        final neighborDirection = HexPosition.oppositeDirection(direction);
        final neighborColor = neighbor.edgeColor(neighborDirection);

        if (newTileColor != neighborColor) {
          return false;
        }
      }
    }

    return true;
  }

  /// Проверка: фишка должна касаться хотя бы одной существующей фишки
  static bool hasAdjacentTile({
    required HexPosition position,
    required Map<HexPosition, BoardTile> board,
  }) {
    // Если поле пустое, любая позиция валидна
    if (board.isEmpty) return true;

    // Проверяем всех соседей
    for (int direction = 0; direction < 6; direction++) {
      final neighborPos = position.neighbor(direction);
      if (board.containsKey(neighborPos)) {
        return true;
      }
    }

    return false;
  }

  /// Полная проверка возможности размещения
  static bool canPlace({
    required BoardTile newTile,
    required Map<HexPosition, BoardTile> board,
  }) {
    // Позиция не должна быть занята
    if (board.containsKey(newTile.position)) {
      return false;
    }

    // Должна касаться хотя бы одной фишки (если поле не пустое)
    if (!hasAdjacentTile(position: newTile.position, board: board)) {
      return false;
    }

    // Золотое Правило
    if (!validateGoldenRule(newTile: newTile, board: board)) {
      return false;
    }

    return true;
  }

  /// Найти все ниши (пустые позиции с ровно 3 занятыми соседями)
  static Set<HexPosition> findNiches(Map<HexPosition, BoardTile> board) {
    if (board.isEmpty) return {};
    final neighborCount = <HexPosition, int>{};
    for (final pos in board.keys) {
      for (final neighbor in pos.neighbors) {
        if (!board.containsKey(neighbor)) {
          neighborCount[neighbor] = (neighborCount[neighbor] ?? 0) + 1;
        }
      }
    }
    final niches = <HexPosition>{};
    for (final entry in neighborCount.entries) {
      if (entry.value == 3) niches.add(entry.key);
    }
    return niches;
  }

  /// Проверка: подходит ли фишка для закрытия данной ниши
  static bool canFillNiche({
    required BoardTile newTile,
    required Map<HexPosition, BoardTile> board,
  }) {
    final position = newTile.position;
    if (board.containsKey(position)) return false;

    int occupied = 0;
    for (int d = 0; d < 6; d++) {
      final np = position.neighbor(d);
      if (board.containsKey(np)) {
        occupied++;
        final nb = board[np]!;
        final myColor = newTile.edgeColor(d);
        final nbDir = HexPosition.oppositeDirection(d);
        final nbColor = nb.edgeColor(nbDir);
        if (myColor != nbColor) return false;
      }
    }
    return occupied == 3;
  }

  /// Есть ли у игрока фишка, подходящая хоть для одной ниши
  static bool hasFillableNiche({
    required List<Tile> hand,
    required Map<HexPosition, BoardTile> board,
  }) {
    final niches = findNiches(board);
    if (niches.isEmpty) return false;
    for (final np in niches) {
      for (final tile in hand) {
        for (int rot = 0; rot < 6; rot++) {
          final bt = BoardTile(tile: tile, position: np, rotation: rot);
          if (canFillNiche(newTile: bt, board: board)) return true;
        }
      }
    }
    return false;
  }

  /// Ниши, которые данная фишка может закрыть (перебором всех 6 поворотов).
  /// Используется в пасьянсе: если список непуст, фишку нужно класть только
  /// в один из этих forced-мест; если пуст — разрешён свободный ход.
  static Set<HexPosition> forcedSpacesForTile({
    required Tile tile,
    required Map<HexPosition, BoardTile> board,
  }) {
    final niches = findNiches(board);
    if (niches.isEmpty) return {};
    final result = <HexPosition>{};
    for (final np in niches) {
      for (int rot = 0; rot < 6; rot++) {
        final bt = BoardTile(tile: tile, position: np, rotation: rot);
        if (canFillNiche(newTile: bt, board: board)) {
          result.add(np);
          break;
        }
      }
    }
    return result;
  }

  // ---- Три ограничения (действуют пока есть банк) ----

  /// Ограничение 1: создаёт нишу с тремя линиями одного цвета?
  static bool wouldCreateMonochromeNiche({
    required BoardTile newTile,
    required Map<HexPosition, BoardTile> board,
  }) {
    final after = Map<HexPosition, BoardTile>.from(board);
    after[newTile.position] = newTile;
    final oldNiches = findNiches(board);
    final newNiches = findNiches(after)..removeAll(oldNiches);
    for (final n in newNiches) {
      LineColor? first;
      bool same = true;
      for (int d = 0; d < 6; d++) {
        final np = n.neighbor(d);
        if (after.containsKey(np)) {
          final nb = after[np]!;
          final color = nb.edgeColor(HexPosition.oppositeDirection(d));
          if (first == null) { first = color; } else if (color != first) { same = false; break; }
        }
      }
      if (same && first != null) return true;
    }
    return false;
  }

  /// Ограничение 2: 4+ соседей одного цвета у пустой клетки (четырёхсторонняя ниша)
  static bool wouldCreateFourSidedNiche({
    required BoardTile newTile,
    required Map<HexPosition, BoardTile> board,
  }) {
    final after = Map<HexPosition, BoardTile>.from(board);
    after[newTile.position] = newTile;
    for (int d = 0; d < 6; d++) {
      final ep = newTile.position.neighbor(d);
      if (after.containsKey(ep)) continue;
      Map<LineColor, int> colorCount = {};
      for (int dd = 0; dd < 6; dd++) {
        final np = ep.neighbor(dd);
        if (after.containsKey(np)) {
          final color = after[np]!.edgeColor(HexPosition.oppositeDirection(dd));
          colorCount[color] = (colorCount[color] ?? 0) + 1;
          if (colorCount[color]! >= 4) return true;
        }
      }
    }
    return false;
  }

  /// Ограничение 3: контролируемый ряд — 3+ фишки одного цвета с одной стороны новой фишки, 0 с другой
  static bool isInControlledRow({
    required BoardTile newTile,
    required Map<HexPosition, BoardTile> board,
  }) {
    final after = Map<HexPosition, BoardTile>.from(board);
    after[newTile.position] = newTile;
    final colors = <LineColor>{};
    for (int d = 0; d < 6; d++) { colors.add(newTile.edgeColor(d)); }
    for (final color in colors) {
      final dirs = <int>[];
      for (int d = 0; d < 6; d++) {
        if (newTile.edgeColor(d) == color) dirs.add(d);
      }
      if (dirs.length != 2) continue;
      final fwd = _countLine(newTile.position, dirs[0], color, after);
      final bwd = _countLine(newTile.position, dirs[1], color, after);
      if ((fwd >= 3 && bwd == 0) || (bwd >= 3 && fwd == 0)) return true;
    }
    return false;
  }

  static int _countLine(HexPosition pos, int dir, LineColor color, Map<HexPosition, BoardTile> board) {
    int count = 0;
    var cur = pos;
    while (true) {
      cur = cur.neighbor(dir);
      if (!board.containsKey(cur)) break;
      final tileColor = board[cur]!.edgeColor(HexPosition.oppositeDirection(dir));
      if (tileColor != color) break;
      count++;
    }
    return count;
  }

  /// Проверить все три ограничения (банк не пуст)
  static bool checkAllRestrictions({
    required BoardTile newTile,
    required Map<HexPosition, BoardTile> board,
  }) {
    if (wouldCreateMonochromeNiche(newTile: newTile, board: board)) return false;
    if (wouldCreateFourSidedNiche(newTile: newTile, board: board)) return false;
    if (isInControlledRow(newTile: newTile, board: board)) return false;
    return true;
  }
}
