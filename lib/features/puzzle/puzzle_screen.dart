import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/utils/scoring.dart';
import '../../data/tiles_data.dart';
import '../validators/placement_validator.dart';
import '../game/widgets/hex_grid_painter.dart';
import '../../core/models/board_tile.dart';
import '../../core/models/hex_position.dart';
import '../../core/models/line_color.dart';
import '../../core/models/tile.dart';
import '../../core/constants/game_constants.dart';
import '../../core/utils/hex_math.dart';

class PuzzleScreen extends ConsumerStatefulWidget {
  const PuzzleScreen({super.key});

  @override
  ConsumerState<PuzzleScreen> createState() => _PuzzleScreenState();
}

class _PuzzleScreenState extends ConsumerState<PuzzleScreen> {
  List<Tile> _hand = [];
  final Map<HexPosition, BoardTile> _board = {};
  int _tilesPlaced = 0;
  int? _selectedIndex;
  BoardTile? _tentative;

  @override
  void initState() {
    super.initState();
    _startNew();
  }

  void _startNew() {
    final rng = Random();
    final pool = List<Tile>.from(TilesData.allTiles)..shuffle(rng);
    _hand = pool.take(14).toList();
    _board.clear();
    _tilesPlaced = 0;
    _selectedIndex = null;
    _tentative = null;
    setState(() {});
  }

  Color _lineColor(LineColor c) => switch (c) {
    LineColor.red => Colors.red,
    LineColor.blue => Colors.blue,
    LineColor.yellow => Colors.amber,
    LineColor.green => Colors.green,
  };

  @override
  Widget build(BuildContext context) {
    final hexSize = GameConstants.getHexSize(context);

    // valid positions
    final allPositions = <HexPosition, bool>{};
    if (_board.isNotEmpty) {
      for (final pos in _board.keys) {
        allPositions[pos] = false;
        for (final nb in pos.neighbors) {
          if (!_board.containsKey(nb)) allPositions[nb] = true;
        }
      }
    } else {
      allPositions[const HexPosition(0, 0)] = true;
    }
    final niches = PlacementValidator.findNiches(_board);

    Set<HexPosition> tapPositions;
    if (_tilesPlaced > 0 && niches.isNotEmpty && _hand.isNotEmpty) {
      tapPositions = niches;
    } else {
      tapPositions = allPositions.entries.where((e) => e.value).map((e) => e.key).toSet();
    }

    // scores
    String bestColor = '';
    int bestScore = 0;
    for (final c in LineColor.values) {
      final s = Scoring.scoreForColor(c, _board);
      if (s > bestScore) { bestScore = s; bestColor = c.name; }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Пасьянсы'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _startNew),
        ],
      ),
      body: Column(
        children: [
          // top bar
          Container(
            padding: const EdgeInsets.all(8),
            color: Colors.brown.shade800,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Фишек: ${_hand.length}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                if (bestScore > 0)
                  Text('Лучший: $bestColor = $bestScore', style: TextStyle(color: _lineColor(LineColor.values.firstWhere((c) => c.name == bestColor)), fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          // board
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final size = Size(constraints.maxWidth, constraints.maxHeight);
                final center = Offset(size.width / 2, size.height / 2);
                return GestureDetector(
                  onTapUp: (details) {
                    final local = details.localPosition - center;
                    final hex = HexMath.fromPixel(local.dx, local.dy, hexSize);
                    if (!tapPositions.contains(hex)) return;
                    if (_selectedIndex != null && _selectedIndex! < _hand.length) {
                      final tile = _hand[_selectedIndex!];
                      final bt = BoardTile(tile: tile, position: hex, rotation: _tentative?.rotation ?? 0);
                      if (!PlacementValidator.canPlace(newTile: bt, board: _board)) return;
                      // check forced space: if niches exist, must fill one
                      if (_tilesPlaced > 0 && niches.isNotEmpty && !niches.contains(hex)) return;
                      _board[hex] = bt;
                      _hand.removeAt(_selectedIndex!);
                      _tilesPlaced++;
                      _selectedIndex = null;
                      _tentative = null;
                      setState(() {});
                    }
                  },
                  child: CustomPaint(
                    painter: HexGridPainter(
                      validPositions: allPositions,
                      niches: niches,
                      hexSize: hexSize,
                    ),
                    child: Stack(
                      children: [
                        ..._board.entries.map((e) {
                          final pixel = HexMath.toPixel(e.key, hexSize);
                          return Positioned(
                            left: center.dx + pixel.x,
                            top: center.dy + pixel.y,
                            child: Transform.translate(
                              offset: Offset(-hexSize, -hexSize * GameConstants.tileAspectRatio),
                              child: _tileWidget(e.value, hexSize * 2),
                            ),
                          );
                        }),
                        if (_tentative != null)
                          Positioned(
                            left: center.dx + HexMath.toPixel(_tentative!.position, hexSize).x,
                            top: center.dy + HexMath.toPixel(_tentative!.position, hexSize).y,
                            child: Transform.translate(
                              offset: Offset(-hexSize, -hexSize * GameConstants.tileAspectRatio),
                              child: Opacity(opacity: 0.7, child: _tileWidget(_tentative!, hexSize * 2)),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          // hand
          SafeArea(
            top: false,
            child: Container(
              height: 112,
              color: Colors.grey.shade900,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: _hand.isEmpty
                  ? const Center(
                      child: Text(
                        'Все фишки разложены!',
                        style: TextStyle(color: Colors.white, fontSize: 18),
                      ),
                    )
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        final handWidth = constraints.maxWidth;
                        return SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(minWidth: handWidth),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                ...List.generate(_hand.length, (i) {
                                  final tile = _hand[i];
                                  return GestureDetector(
                                    onTap: () {
                                      _selectedIndex = i;
                                      _tentative = null;
                                      setState(() {});
                                    },
                                    child: Container(
                                      margin: const EdgeInsets.symmetric(horizontal: 3),
                                      padding: const EdgeInsets.all(2),
                                      decoration: BoxDecoration(
                                        border: Border.all(color: _selectedIndex == i ? Colors.amber : Colors.grey.shade700, width: _selectedIndex == i ? 3 : 1),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: SizedBox(
                                        width: 70,
                                        height: 60,
                                        child: Image.asset(
                                          tile.assetPath,
                                          fit: BoxFit.contain,
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tileWidget(BoardTile bt, double size) {
    return Transform.rotate(
      angle: bt.rotation * (pi / 3),
      alignment: Alignment.center,
      child: SizedBox(
        width: size,
        height: size * GameConstants.tileAspectRatio,
        child: Image.asset(bt.tile.assetPath, fit: BoxFit.contain),
      ),
    );
  }
}
