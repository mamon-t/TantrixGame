import 'dart:math';
import '../../core/models/board_tile.dart';
import '../../core/models/game_state.dart';
import '../../core/models/hex_position.dart';
import '../../core/models/line_color.dart';
import '../../core/models/tile.dart';
import '../../core/utils/scoring.dart';
import '../validators/placement_validator.dart';

class AiPlayer {
  final Random _rng = Random();

  /// Вычислить лучший ход для AI.
  /// Возвращает BoardTile (фишка + позиция + поворот) или null если ходов нет.
  BoardTile? computeMove({
    required GameState state,
    required List<Tile> hand,
  }) {
    final step = state.currentStep;
    final board = state.board;

    if (step == TurnStep.nicheFill1 || step == TurnStep.nicheFill2) {
      return _findBestNicheFill(hand, board);
    }
    return _findBestFreeMove(hand, board, state.isBankEmpty);
  }

  BoardTile? _findBestNicheFill(
    List<Tile> hand,
    Map<HexPosition, BoardTile> board,
  ) {
    final niches = PlacementValidator.findNiches(board);
    if (niches.isEmpty) return null;

    BoardTile? best;
    double bestScore = -1;

    for (final np in niches) {
      for (final tile in hand) {
        for (int rot = 0; rot < 6; rot++) {
          final bt = BoardTile(tile: tile, position: np, rotation: rot);
          if (!PlacementValidator.canFillNiche(newTile: bt, board: board)) {
            continue;
          }
          final after = Map<HexPosition, BoardTile>.from(board);
          after[np] = bt;
          final score = _evaluateBoard(after);
          if (score > bestScore) {
            bestScore = score;
            best = bt;
          }
        }
      }
    }
    return best;
  }

  BoardTile? _findBestFreeMove(
    List<Tile> hand,
    Map<HexPosition, BoardTile> board,
    bool bankEmpty,
  ) {
    BoardTile? best;
    double bestScore = -1;

    // All empty adjacent positions
    final positions = <HexPosition>{};
    for (final pos in board.keys) {
      for (final nb in pos.neighbors) {
        if (!board.containsKey(nb)) positions.add(nb);
      }
    }
    if (positions.isEmpty) {
      positions.add(const HexPosition(0, 0));
    }

    for (final pos in positions) {
      for (final tile in hand) {
        for (int rot = 0; rot < 6; rot++) {
          final bt = BoardTile(tile: tile, position: pos, rotation: rot);
          if (!PlacementValidator.canPlace(newTile: bt, board: board)) {
            continue;
          }
          if (!bankEmpty &&
              !PlacementValidator.checkAllRestrictions(
                  newTile: bt, board: board)) {
            continue;
          }
          final after = Map<HexPosition, BoardTile>.from(board);
          after[pos] = bt;
          final score = _evaluateBoard(after);
          if (score > bestScore) {
            bestScore = score;
            best = bt;
          }
        }
      }
    }
    return best;
  }

  double _evaluateBoard(Map<HexPosition, BoardTile> board) {
    double total = 0;
    for (final color in LineColor.values) {
      total += Scoring.scoreForColor(color, board).toDouble();
    }
    // Small random factor to break ties
    return total + _rng.nextDouble() * 0.1;
  }
}
