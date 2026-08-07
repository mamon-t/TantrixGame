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
  int _selectedRotation = 0;
  BoardTile? _tentative;
  final TransformationController _boardController = TransformationController();
  Size _lastFitContent = Size.zero;

  @override
  void dispose() {
    _boardController.dispose();
    super.dispose();
  }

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
    _selectedRotation = 0;
    _tentative = null;
    _boardController.value = Matrix4.identity();
    _lastFitContent = Size.zero;
    setState(() {});
  }

  void _rotateSelected() {
    if (_selectedIndex == null || _selectedIndex! >= _hand.length) return;
    _selectedRotation = (_selectedRotation + 1) % 6;
    setState(() {});
  }

  Color _lineColor(LineColor c) => switch (c) {
    LineColor.red => Colors.red,
    LineColor.blue => Colors.blue,
    LineColor.yellow => Colors.amber,
    LineColor.green => Colors.green,
  };

  /// Автоподгонка поля: когда кластер выходит за экран, вписываем его в экран.
  void _maybeFitBoard({
    required double contentW,
    required double contentH,
    required double viewportW,
    required double viewportH,
  }) {
    final fits = contentW <= viewportW && contentH <= viewportH;
    if (fits) {
      _lastFitContent = Size(contentW, contentH);
      // Возврат из устаревшего зума (например, после поворота экрана).
      if (_boardController.value.getMaxScaleOnAxis() < 0.999) {
        _boardController.value = Matrix4.identity();
      }
      return;
    }
    final grew = contentW > _lastFitContent.width ||
        contentH > _lastFitContent.height;
    if (!grew) return;
    _lastFitContent = Size(contentW, contentH);

    final scale = min(viewportW / contentW, viewportH / contentH)
        .clamp(0.1, 1.0);
    final tx = (viewportW - contentW * scale) / 2;
    final ty = (viewportH - contentH * scale) / 2;
    _boardController.value =
        Matrix4.diagonal3Values(scale, scale, 1)..setTranslationRaw(tx, ty, 0);
  }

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

    // Свободные ходы — любые пустые соседние позиции.
    final freePositions = allPositions.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toSet();

    Set<HexPosition> tapPositions;
    if (_tilesPlaced > 0 &&
        _selectedIndex != null &&
        _selectedIndex! < _hand.length) {
      // Принуждение действует только на выбранную фишку: если она может
      // закрыть нишу — разрешаем ставить только туда; иначе — свободный ход.
      final forced = PlacementValidator.forcedSpacesForTile(
        tile: _hand[_selectedIndex!],
        board: _board,
      );
      tapPositions = forced.isNotEmpty ? forced : freePositions;
    } else if (_tilesPlaced > 0 && niches.isNotEmpty && _hand.isNotEmpty) {
      // Фишка ещё не выбрана: подсвечиваем ниши как подсказку.
      tapPositions = niches;
    } else {
      tapPositions = freePositions;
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
                final viewport =
                    Size(constraints.maxWidth, constraints.maxHeight);

                var minX = 0.0, maxX = 0.0, minY = 0.0, maxY = 0.0;
                var first = true;
                void include(HexPosition p) {
                  final px = HexMath.toPixel(p, hexSize);
                  if (first) {
                    minX = maxX = px.x;
                    minY = maxY = px.y;
                    first = false;
                  } else {
                    minX = min(minX, px.x);
                    maxX = max(maxX, px.x);
                    minY = min(minY, px.y);
                    maxY = max(maxY, px.y);
                  }
                }

                for (final pos in allPositions.keys) {
                  include(pos);
                }
                if (_tentative != null) {
                  include(_tentative!.position);
                }

                final contentW = (maxX - minX) + 2 * hexSize;
                final contentH = (maxY - minY) +
                    2 * hexSize * GameConstants.tileAspectRatio;
                final childW = max(viewport.width, contentW);
                final childH = max(viewport.height, contentH);
                final contentOrigin = Offset(
                  childW / 2 - (minX + maxX) / 2,
                  childH / 2 - (minY + maxY) / 2,
                );

                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!mounted) return;
                  _maybeFitBoard(
                    contentW: contentW,
                    contentH: contentH,
                    viewportW: viewport.width,
                    viewportH: viewport.height,
                  );
                });

                return InteractiveViewer(
                  transformationController: _boardController,
                  constrained: false,
                  minScale: 0.1,
                  maxScale: 3.0,
                  child: GestureDetector(
                    onTapUp: (details) {
                      final local = details.localPosition - contentOrigin;
                      final hex = HexMath.fromPixel(local.dx, local.dy, hexSize);
                      if (!tapPositions.contains(hex)) return;
                      if (_selectedIndex != null &&
                          _selectedIndex! < _hand.length) {
                        final tile = _hand[_selectedIndex!];
                        final bt = BoardTile(
                            tile: tile,
                            position: hex,
                            rotation: _selectedRotation);
                        if (!PlacementValidator.canPlace(
                            newTile: bt, board: _board)) return;
                        // forced-место: если фишка может закрыть нишу,
                        // ставить можно только в неё, иначе — свободный ход.
                        if (_tilesPlaced > 0) {
                          final forced = PlacementValidator.forcedSpacesForTile(
                            tile: tile,
                            board: _board,
                          );
                          if (forced.isNotEmpty && !forced.contains(hex)) {
                            return;
                          }
                        }
                        _board[hex] = bt;
                        _hand.removeAt(_selectedIndex!);
                        _tilesPlaced++;
                        _selectedIndex = null;
                        _selectedRotation = 0;
                        setState(() {});
                      }
                    },
                    child: SizedBox(
                      width: childW,
                      height: childH,
                      child: CustomPaint(
                        painter: HexGridPainter(
                          validPositions: allPositions,
                          niches: niches,
                          hexSize: hexSize,
                          origin: contentOrigin,
                        ),
                        child: Stack(
                          children: [
                            ..._board.entries.map((e) {
                              final pixel = HexMath.toPixel(e.key, hexSize);
                              return Positioned(
                                left: contentOrigin.dx + pixel.x,
                                top: contentOrigin.dy + pixel.y,
                                child: Transform.translate(
                                  offset: Offset(-hexSize, -hexSize * GameConstants.tileAspectRatio),
                                  child: _tileWidget(e.value, hexSize * 2),
                                ),
                              );
                            }),
                            if (_tentative != null)
                              Positioned(
                                left: contentOrigin.dx + HexMath.toPixel(_tentative!.position, hexSize).x,
                                top: contentOrigin.dy + HexMath.toPixel(_tentative!.position, hexSize).y,
                                child: Transform.translate(
                                  offset: Offset(-hexSize, -hexSize * GameConstants.tileAspectRatio),
                                  child: Opacity(opacity: 0.7, child: _tileWidget(_tentative!, hexSize * 2)),
                                ),
                              ),
                          ],
                        ),
                      ),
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
                  : Row(
                      children: [
                        Expanded(
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final handWidth = constraints.maxWidth;
                              return SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: ConstrainedBox(
                                  constraints:
                                      BoxConstraints(minWidth: handWidth),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.center,
                                    children: [
                                      ...List.generate(_hand.length, (i) {
                                        final tile = _hand[i];
                                        return GestureDetector(
                                          onTap: () {
                                            _selectedIndex = i;
                                            _selectedRotation = 0;
                                            _tentative = null;
                                            setState(() {});
                                          },
                                          child: Container(
                                            margin: const EdgeInsets.symmetric(
                                                horizontal: 3),
                                            padding: const EdgeInsets.all(2),
                                            decoration: BoxDecoration(
                                              border: Border.all(
                                                  color: _selectedIndex == i
                                                      ? Colors.amber
                                                      : Colors.grey.shade700,
                                                  width: _selectedIndex == i
                                                      ? 3
                                                      : 1),
                                              borderRadius:
                                                  BorderRadius.circular(4),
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
                        IconButton(
                          icon: const Icon(Icons.rotate_right,
                              color: Colors.white, size: 26),
                          tooltip: 'Повернуть',
                          onPressed:
                              _selectedIndex == null ? null : _rotateSelected,
                        ),
                      ],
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
