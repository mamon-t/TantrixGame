import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/board_tile.dart';
import '../../../core/models/game_state.dart';
import '../../../core/models/hex_position.dart';
import '../../../core/models/line_color.dart';
import '../../../core/models/move.dart';
import '../../../core/models/player.dart';
import '../../../core/models/tile.dart';
import '../../../core/services/audio_service.dart';
import '../../../core/providers/settings_provider.dart';
import '../../../data/tiles_data.dart';
import '../../ai/ai_player.dart';
import '../../validators/placement_validator.dart';

final _ai = AiPlayer();

final playerColorProvider = StateProvider<LineColor?>((ref) => null);

class GameController extends StateNotifier<GameState> {
  int? selectedHandIndex;
  BoardTile? tentativeTile;
  String? errorMessage;
  final AudioService? _audio;

  GameController({AudioService? audio, LineColor? playerColor})
      : _audio = audio,
        super(_createInitialState(playerColor: playerColor)) {
    _autoSkipIfNeeded();
  }

  static GameState _createInitialState({LineColor? playerColor}) {
    final usedColor = playerColor ?? LineColor.red;
    final aiColor = LineColor.values.firstWhere((c) => c != usedColor);
    final player = Player(
      name: 'Игрок',
      type: PlayerType.human,
      index: 0,
      color: usedColor,
    );
    final ai = Player(
      name: 'AI',
      type: PlayerType.ai,
      index: 1,
      color: aiColor,
    );

    final allTiles = List<Tile>.from(TilesData.allTiles)..shuffle();

    final playerDraw = allTiles.removeAt(0);
    final aiDraw = allTiles.removeAt(0);

    final firstPlayer = playerDraw.number > aiDraw.number ? 0 : 1;

    allTiles.add(playerDraw);
    allTiles.add(aiDraw);

    return GameState.initial(
      players: [player, ai],
      allTiles: allTiles,
    ).copyWith(currentPlayerIndex: firstPlayer);
  }

  void _autoSkipIfNeeded() {
    if (state.phase != GamePhase.playing) return;
    _markOverIfNeeded();
    if (state.phase != GamePhase.playing) return;
    if (state.currentPlayer.isAI) {
      _skipAITurn();
      return;
    }
    if (state.currentStep != TurnStep.freeMove && !_hasFillableNiche()) {
      _advanceStep();
      _maybeStartAI();
    }
  }

  void _skipAITurn() {
    Future.delayed(const Duration(milliseconds: 400), () {
      if (state.phase != GamePhase.playing || !state.currentPlayer.isAI) return;
      _doAIStep();
    });
  }

  void _doAIStep() {
    final move = _ai.computeMove(state: state, hand: state.currentHand);
    if (move == null) {
      _advanceStep();
      _maybeStartAI();
      return;
    }

    final tileIndex = state.currentHand.indexOf(move.tile);
    if (tileIndex < 0) return;

    final newBoard = Map<HexPosition, BoardTile>.from(state.board);
    newBoard[move.position] = move;

    final newHands = List<List<Tile>>.from(state.hands);
    final h = List<Tile>.from(newHands[state.currentPlayerIndex]);
    h.removeAt(tileIndex);
    newHands[state.currentPlayerIndex] = h;

    final newMoveHistory = List<Move>.from(state.moveHistory)
      ..add(Move(
        playerIndex: state.currentPlayerIndex,
        boardTile: move,
        turnNumber: state.turnNumber,
        stepType: state.currentStep.name,
        timestamp: DateTime.now(),
      ));

    state = state.copyWith(
      board: newBoard,
      hands: newHands,
      moveHistory: newMoveHistory,
    );
    _audio?.playPlace();

    drawTile();

    if (_isGameOver()) {
      _audio?.playGameEnd();
      state = state.copyWith(phase: GamePhase.ended);
      return;
    }

    _advanceStep();
    _maybeStartAI();
  }

  void _maybeStartAI() {
    if (state.currentPlayer.isAI && state.phase == GamePhase.playing) {
      _skipAITurn();
    }
  }

  void selectTile(int handIndex) {
    if (state.currentPlayer.isAI) return;
    if (tentativeTile != null) tentativeTile = null;
    selectedHandIndex = handIndex;
    state = state.copyWith();
  }

  void onHexTap(HexPosition position) {
    if (state.currentPlayer.isAI) return;
    if (state.board.containsKey(position) &&
        tentativeTile?.position != position) return;
    if (tentativeTile != null && tentativeTile!.position == position) {
      tentativeTile = null;
      state = state.copyWith();
      return;
    }
    if (selectedHandIndex != null &&
        selectedHandIndex! < state.currentHand.length) {
      final tile = state.currentHand[selectedHandIndex!];
      tentativeTile = BoardTile(tile: tile, position: position, rotation: 0);
      state = state.copyWith();
    }
  }

  void rotateTentativeTile() {
    if (state.currentPlayer.isAI) return;
    if (tentativeTile != null) {
      tentativeTile = tentativeTile!.withRotation(tentativeTile!.rotation + 1);
      _audio?.playRotate();
      state = state.copyWith();
    }
  }

  void confirmMove() {
    if (state.currentPlayer.isAI) return;
    errorMessage = null;
    if (tentativeTile == null) return;

    final step = state.currentStep;

    if (step == TurnStep.nicheFill1 || step == TurnStep.nicheFill2) {
      final niches = PlacementValidator.findNiches(state.board);
      if (!niches.contains(tentativeTile!.position)) {
        errorMessage = 'Сначала нужно закрыть нишу!';
        _audio?.playError();
        state = state.copyWith();
        return;
      }
      if (!PlacementValidator.canFillNiche(
        newTile: tentativeTile!,
        board: state.board,
      )) {
        errorMessage = 'Эта фишка не подходит для данной ниши.';
        _audio?.playError();
        state = state.copyWith();
        return;
      }
    } else {
      if (!PlacementValidator.canPlace(
        newTile: tentativeTile!,
        board: state.board,
      )) {
        errorMessage = 'Нарушение Золотого Правила!';
        _audio?.playError();
        state = state.copyWith();
        return;
      }
      if (!state.isBankEmpty) {
        if (!PlacementValidator.checkAllRestrictions(
          newTile: tentativeTile!,
          board: state.board,
        )) {
          errorMessage = 'Нарушение ограничения!';
          _audio?.playError();
          state = state.copyWith();
          return;
        }
      }
    }

    final newBoard = Map<HexPosition, BoardTile>.from(state.board);
    newBoard[tentativeTile!.position] = tentativeTile!;

    final newHands = List<List<Tile>>.from(state.hands);
    final hand = List<Tile>.from(newHands[state.currentPlayerIndex]);
    hand.removeAt(selectedHandIndex!);
    newHands[state.currentPlayerIndex] = hand;

    final newMoveHistory = List<Move>.from(state.moveHistory)
      ..add(Move(
        playerIndex: state.currentPlayerIndex,
        boardTile: tentativeTile!,
        turnNumber: state.turnNumber,
        stepType: state.currentStep.name,
        timestamp: DateTime.now(),
      ));

    state = state.copyWith(
      board: newBoard,
      hands: newHands,
      moveHistory: newMoveHistory,
    );

    if (step == TurnStep.nicheFill1 || step == TurnStep.nicheFill2) {
      _audio?.playNicheClose();
    } else {
      _audio?.playPlace();
    }

    drawTile();
    tentativeTile = null;
    selectedHandIndex = null;

    if (_isGameOver()) {
      _audio?.playGameEnd();
      state = state.copyWith(phase: GamePhase.ended);
      return;
    }

    _advanceStep();
    _maybeStartAI();
  }

  void _advanceStep({bool force = false}) {
    if (state.phase == GamePhase.ended) return;

    // Если на шаге ниш и есть чем закрыть — остаёмся (кроме принудительного skip)
    if (!force &&
        (state.currentStep == TurnStep.nicheFill1 ||
            state.currentStep == TurnStep.nicheFill2) &&
        _hasFillableNiche()) {
      return;
    }

    // Переход на следующий шаг
    TurnStep nextStep;
    bool switchPlayer = false;

    if (state.currentStep == TurnStep.nicheFill1) {
      nextStep = TurnStep.freeMove;
    } else if (state.currentStep == TurnStep.freeMove) {
      nextStep = TurnStep.nicheFill2;
    } else {
      nextStep = TurnStep.nicheFill1;
      switchPlayer = true;
    }

    state = state.copyWith(
      currentStep: nextStep,
      currentPlayerIndex: switchPlayer
          ? (state.currentPlayerIndex + 1) % state.players.length
          : state.currentPlayerIndex,
      turnNumber: switchPlayer ? state.turnNumber + 1 : state.turnNumber,
    );

    // Если после перехода ходов больше нет — завершаем игру.
    _markOverIfNeeded();
    if (state.phase != GamePhase.playing) return;

    // Авто-пропуск ниш, если нечем закрыть
    if (nextStep != TurnStep.freeMove && !_hasFillableNiche()) {
      _advanceStep();
    }
  }

  bool _hasFillableNiche() {
    return PlacementValidator.hasFillableNiche(
      hand: state.currentHand,
      board: state.board,
    );
  }

  bool _isGameOver() {
    // Игра завершается, когда банк пуст и ни одну оставшуюся фишку
    // из любых рук нельзя легально выложить на свободный ход.
    if (!state.isBankEmpty) return false;

    final positions = <HexPosition>{};
    if (state.board.isEmpty) {
      positions.add(const HexPosition(0, 0));
    } else {
      for (final pos in state.board.keys) {
        for (final nb in pos.neighbors) {
          if (!state.board.containsKey(nb)) positions.add(nb);
        }
      }
    }
    if (positions.isEmpty) positions.add(const HexPosition(0, 0));

    for (final hand in state.hands) {
      for (final tile in hand) {
        for (final pos in positions) {
          for (int rot = 0; rot < 6; rot++) {
            final bt =
                BoardTile(tile: tile, position: pos, rotation: rot);
            if (PlacementValidator.canPlace(newTile: bt, board: state.board)) {
              return false;
            }
          }
        }
      }
    }
    return true;
  }

  /// Переводит игру в фазу окончания, если больше нечего ходить.
  void _markOverIfNeeded() {
    if (state.phase != GamePhase.playing) return;
    if (_isGameOver()) {
      _audio?.playGameEnd();
      state = state.copyWith(phase: GamePhase.ended);
    }
  }

  void drawTile() {
    if (state.bank.isEmpty) return;
    final newHands = List<List<Tile>>.from(state.hands);
    final hand = List<Tile>.from(newHands[state.currentPlayerIndex]);
    hand.add(state.bank.first);
    newHands[state.currentPlayerIndex] = hand;
    final newBank = List<Tile>.from(state.bank)..removeAt(0);
    state = state.copyWith(hands: newHands, bank: newBank);
  }

  void cancelMove() {
    if (state.currentPlayer.isAI) return;
    tentativeTile = null;
    selectedHandIndex = null;
    state = state.copyWith();
  }

  /// Принудительно пропустить ступень (доступно игроку на любом шаге).
  void skipStep() {
    if (state.currentPlayer.isAI) return;
    if (state.phase == GamePhase.ended) return;
    errorMessage = null;
    tentativeTile = null;
    selectedHandIndex = null;
    _advanceStep(force: true);
    _markOverIfNeeded();
    _maybeStartAI();
  }
}

final audioServiceProvider = Provider<AudioService>((ref) {
  final service = AudioService();
  ref.onDispose(() => service.dispose());
  ref.listen(settingsProvider, (_, next) {
    service.setEnabled(next.soundEnabled);
  });
  return service;
});

final gameControllerProvider = StateNotifierProvider<GameController, GameState>(
  (ref) => GameController(
    audio: ref.read(audioServiceProvider),
    playerColor: ref.read(playerColorProvider),
  ),
);
