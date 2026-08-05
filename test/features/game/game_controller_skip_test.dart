import 'package:flutter_test/flutter_test.dart';
import 'package:tantrix_game/core/models/board_tile.dart';
import 'package:tantrix_game/core/models/game_state.dart';
import 'package:tantrix_game/core/models/hex_position.dart';
import 'package:tantrix_game/core/models/line_color.dart';
import 'package:tantrix_game/core/models/player.dart';
import 'package:tantrix_game/core/models/tile.dart';
import 'package:tantrix_game/features/game/controllers/game_controller.dart';
import 'package:tantrix_game/features/validators/placement_validator.dart';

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

/// Строит состояние: вокруг пустой клетки (0,0) три фишки, образующие нишу,
/// в руке есть фишка, которой нишу можно закрыть.
GameState _stateWithFillableNiche() {
  final players = [
    Player(name: 'Игрок', type: PlayerType.human, index: 0, color: LineColor.red),
    Player(name: 'AI', type: PlayerType.ai, index: 1, color: LineColor.blue),
  ];

  // Фишка-«затычка»: рёбра 2,3,4 — красные (смотрят на нишу).
  final filling = _tile(100, 'BBRRRB');
  // Соседи: у каждого красное ребро, обращённое к (0,0).
  final n1 = _tile(101, 'BBBBBR'); // (1,0)  — ребро 5 смотрит на (0,0)
  final n2 = _tile(102, 'RBBBBB'); // (0,1)  — ребро 0 смотрит на (0,0)
  final n3 = _tile(103, 'BRBBBB'); // (-1,1) — ребро 1 смотрит на (0,0)

  final board = <HexPosition, BoardTile>{
    HexPosition(1, 0): BoardTile(tile: n1, position: const HexPosition(1, 0), rotation: 0),
    HexPosition(0, 1): BoardTile(tile: n2, position: const HexPosition(0, 1), rotation: 0),
    HexPosition(-1, 1): BoardTile(tile: n3, position: const HexPosition(-1, 1), rotation: 0),
  };

  return GameState(
    players: players,
    bank: [_tile(1, 'YYYYYY')],
    hands: [
      [filling],
      [_tile(2, 'BBBBBB')],
    ],
    board: board,
    currentPlayerIndex: 0,
    currentStep: TurnStep.nicheFill1,
    turnNumber: 1,
    moveHistory: [],
    phase: GamePhase.playing,
  );
}

void main() {
  test('Skip принудительно пропускает ступень с заполняемой нишей', () {
    final controller = _TestGameController();
    final state = _stateWithFillableNiche();

    // Убеждаемся, что ниша действительно заполняема (иначе тест бессмысленен).
    final hasNiche = PlacementValidator.hasFillableNiche(
      hand: state.currentHand,
      board: state.board,
    );
    expect(hasNiche, isTrue, reason: 'Тестовое состояние должно иметь заполняемую нишу');

    controller.replaceState(state);
    expect(controller.state.currentStep, TurnStep.nicheFill1);

    controller.skipStep();

    expect(controller.state.currentStep, TurnStep.freeMove,
        reason: 'Skip должен переводить со ступени заполнения ниш на свободный ход');
  });
}
