import 'board_tile.dart';

/// Запись одного хода (для истории и replay).
class Move {
  final int playerIndex;
  final BoardTile boardTile;
  final int turnNumber; // номер хода в партии
  final String stepType; // 'niche1', 'free', 'niche2'
  final DateTime timestamp;

  const Move({
    required this.playerIndex,
    required this.boardTile,
    required this.turnNumber,
    required this.stepType,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'playerIndex': playerIndex,
        'tileNumber': boardTile.tile.number,
        'q': boardTile.position.q,
        'r': boardTile.position.r,
        'rotation': boardTile.rotation,
        'turnNumber': turnNumber,
        'stepType': stepType,
        'timestamp': timestamp.toIso8601String(),
      };

  @override
  String toString() =>
      'Move(P$playerIndex #${boardTile.tile.number} turn=$turnNumber $stepType)';
}