import 'dart:math';
import '../models/board_tile.dart';
import '../models/hex_position.dart';
import '../models/line_color.dart';

class Scoring {
  Scoring._();

  static int longestLine(LineColor color, Map<HexPosition, BoardTile> board) {
    final adj = _buildColorGraph(color, board);
    if (adj.isEmpty) return 0;

    final visited = <BoardTile>{};
    int best = 0;

    for (final tile in adj.keys) {
      if (visited.contains(tile)) continue;
      final component = <BoardTile>{};
      _dfs(tile, adj, visited, component);

      final endpoints = component.where((t) => adj[t]!.length == 1).length;
      if (endpoints > 0) {
        best = max(best, component.length);
      }
    }
    return best;
  }

  static int longestLoop(LineColor color, Map<HexPosition, BoardTile> board) {
    final adj = _buildColorGraph(color, board);
    if (adj.isEmpty) return 0;

    final visited = <BoardTile>{};
    int best = 0;

    for (final tile in adj.keys) {
      if (visited.contains(tile)) continue;
      final component = <BoardTile>{};
      _dfs(tile, adj, visited, component);

      final isCycle = component.every((t) => adj[t]!.length == 2);
      if (isCycle && component.length > 2) {
        best = max(best, component.length);
      }
    }
    return best;
  }

  static int scoreForColor(
      LineColor color, Map<HexPosition, BoardTile> board) {
    return max(longestLine(color, board), longestLoop(color, board) * 2);
  }

  static Map<BoardTile, List<BoardTile>> _buildColorGraph(
      LineColor color, Map<HexPosition, BoardTile> board) {
    final adj = <BoardTile, List<BoardTile>>{};

    for (final entry in board.entries) {
      final pos = entry.key;
      final tile = entry.value;

      for (int d = 0; d < 6; d++) {
        if (tile.edgeColor(d) != color) continue;
        final np = pos.neighbor(d);
        final nb = board[np];
        if (nb == null) continue;
        final nd = HexPosition.oppositeDirection(d);
        if (nb.edgeColor(nd) != color) continue;

        adj.putIfAbsent(tile, () => []);
        adj.putIfAbsent(nb, () => []);
        if (!adj[tile]!.contains(nb)) adj[tile]!.add(nb);
        if (!adj[nb]!.contains(tile)) adj[nb]!.add(tile);
      }
    }

    // Add isolated tiles with this color (degree 0 but still on the board)
    for (final entry in board.entries) {
      final tile = entry.value;
      if (!adj.containsKey(tile)) {
        for (int d = 0; d < 6; d++) {
          if (tile.edgeColor(d) == color) {
            adj[tile] = [];
            break;
          }
        }
      }
    }

    return adj;
  }

  static void _dfs(
    BoardTile current,
    Map<BoardTile, List<BoardTile>> adj,
    Set<BoardTile> visited,
    Set<BoardTile> component,
  ) {
    if (visited.contains(current)) return;
    visited.add(current);
    component.add(current);
    for (final nb in adj[current] ?? []) {
      _dfs(nb, adj, visited, component);
    }
  }
}
