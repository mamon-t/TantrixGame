import 'board_tile.dart';
import 'hex_position.dart';
import 'move.dart';
import 'player.dart';
import 'tile.dart';

/// Фаза игры
enum GamePhase { setup, playing, ended }

/// Ступень хода
enum TurnStep { nicheFill1, freeMove, nicheFill2 }

/// Полное состояние игры
class GameState {
  final List<Player> players;
  final List<Tile> bank; // фишки в мешке
  final List<List<Tile>> hands; // руки игроков [playerIndex][tileIndex]
  final Map<HexPosition, BoardTile> board; // поле
  final int currentPlayerIndex;
  final TurnStep currentStep;
  final int turnNumber;
  final List<Move> moveHistory;
  final GamePhase phase;

  const GameState({
    required this.players,
    required this.bank,
    required this.hands,
    required this.board,
    required this.currentPlayerIndex,
    required this.currentStep,
    required this.turnNumber,
    required this.moveHistory,
    required this.phase,
  });

  Player get currentPlayer => players[currentPlayerIndex];
  List<Tile> get currentHand => hands[currentPlayerIndex];
  bool get isBankEmpty => bank.isEmpty;

  /// Начальное состояние (пустое)
  factory GameState.initial({
    required List<Player> players,
    required List<Tile> allTiles,
  }) {
    // Перемешиваем все фишки
    final shuffled = List<Tile>.from(allTiles)..shuffle();

    // Банк = все фишки
    final bank = List<Tile>.from(shuffled);

    // Раздаём по 6 каждому
    final hands = <List<Tile>>[];
    for (var i = 0; i < players.length; i++) {
      final hand = bank.take(6).toList();
      bank.removeRange(0, 6);
      hands.add(hand);
    }

    return GameState(
      players: players,
      bank: bank,
      hands: hands,
      board: {},
      currentPlayerIndex: 0,
      currentStep: TurnStep.nicheFill1,
      turnNumber: 1,
      moveHistory: [],
      phase: GamePhase.playing,
    );
  }

  /// Копия с изменениями
  GameState copyWith({
    List<Player>? players,
    List<Tile>? bank,
    List<List<Tile>>? hands,
    Map<HexPosition, BoardTile>? board,
    int? currentPlayerIndex,
    TurnStep? currentStep,
    int? turnNumber,
    List<Move>? moveHistory,
    GamePhase? phase,
  }) {
    return GameState(
      players: players ?? this.players,
      bank: bank ?? this.bank,
      hands: hands ?? this.hands,
      board: board ?? this.board,
      currentPlayerIndex: currentPlayerIndex ?? this.currentPlayerIndex,
      currentStep: currentStep ?? this.currentStep,
      turnNumber: turnNumber ?? this.turnNumber,
      moveHistory: moveHistory ?? this.moveHistory,
      phase: phase ?? this.phase,
    );
  }
}