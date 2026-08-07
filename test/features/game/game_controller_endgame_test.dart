import 'package:flutter_test/flutter_test.dart';
import 'package:tantrix_game/core/models/board_tile.dart';
import 'package:tantrix_game/core/models/game_state.dart';
import 'package:tantrix_game/core/models/hex_position.dart';
import 'package:tantrix_game/core/models/line_color.dart';
import 'package:tantrix_game/core/models/player.dart';
import 'package:tantrix_game/core/models/tile.dart';
import 'package:tantrix_game/features/game/controllers/game_controller.dart';

/// Контроллер с возможностью подменить состояние для тестов.
class _TestGameController extends GameController {
  _TestGameController() : super(playerColor: LineColor.red);

  void replaceState(GameState s) => state = s;
}

Tile _tile(int number, String scheme) {
  return Tile(
    number: number,
    numberColor: TileNumberColor.white,
    scheme: scheme,
    edges: List.generate(6, (i) => LineColor.fromChar(scheme[i])),
    assetPath: 'images/tile_$number.png',
  );
}

List<Player> _players() => [
      Player(
        name: 'Игрок',
        type: PlayerType.human,
        index: 0,
        color: LineColor.red,
      ),
      Player(
        name: 'AI',
        type: PlayerType.ai,
        index: 1,
        color: LineColor.blue,
      ),
    ];

/// Пустой банк, обе руки пусты: игра должна завершиться.
GameState _allTilesPlaced() {
  return GameState(
    players: _players(),
    bank: [],
    hands: [
      [],
      [],
    ],
    board: <HexPosition, BoardTile>{
      const HexPosition(0, 0): BoardTile(
        tile: _tile(1, 'YYYYYY'),
        position: const HexPosition(0, 0),
        rotation: 0,
      ),
    },
    currentPlayerIndex: 0,
    currentStep: TurnStep.freeMove,
    turnNumber: 10,
    moveHistory: [],
    phase: GamePhase.playing,
  );
}

/// Пустой банк, в руке игрока фишка, которую невозможно выложить легально:
/// у базовых фишек все рёбра жёлтые, а единственная оставшаяся — красная.
GameState _stuckWithUnplaceableTile() {
  final base = _tile(201, 'YYYYYY');
  final leftover = _tile(202, 'RRRRRR');
  return GameState(
    players: _players(),
    bank: [],
    hands: [
      [leftover],
      [],
    ],
    board: <HexPosition, BoardTile>{
      const HexPosition(0, 0): BoardTile(
        tile: base,
        position: const HexPosition(0, 0),
        rotation: 0,
      ),
      const HexPosition(1, 0): BoardTile(
        tile: base,
        position: const HexPosition(1, 0),
        rotation: 0,
      ),
    },
    currentPlayerIndex: 0,
    currentStep: TurnStep.freeMove,
    turnNumber: 10,
    moveHistory: [],
    phase: GamePhase.playing,
  );
}

void main() {
  test('Игра завершается, когда банк пуст и все руки пусты', () {
    final controller = _TestGameController();
    controller.replaceState(_allTilesPlaced());
    expect(controller.state.phase, GamePhase.playing);

    // Skip на свободном ходе человека запускает переход ступени и проверку конца.
    controller.skipStep();

    expect(controller.state.phase, GamePhase.ended,
        reason: 'Все фишки разложены — игра должна завершиться');
  });

  test('Игра завершается, если в руке осталась только невыкладываемая фишка', () {
    final controller = _TestGameController();
    controller.replaceState(_stuckWithUnplaceableTile());
    expect(controller.state.phase, GamePhase.playing);

    controller.skipStep();

    expect(controller.state.phase, GamePhase.ended,
        reason: 'Нечего ходить с невыкладываемой фишкой — игра должна завершиться');
  });

  test('Игра не завершается, пока есть легальный ход', () {
    final state = _allTilesPlaced();
    // Добавим в руку фишку, которую можно выложить у базовой жёлтой фишки.
    state.hands[0].add(_tile(203, 'YYYYYY'));

    final controller = _TestGameController();
    controller.replaceState(state);

    controller.skipStep();

    expect(controller.state.phase, GamePhase.playing,
        reason: 'Есть фишка, которую можно выложить — игра продолжается');
  });
}