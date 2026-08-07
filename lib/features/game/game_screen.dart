import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/game_constants.dart';
import '../../core/models/board_tile.dart';
import '../../core/models/game_state.dart';
import '../../core/models/hex_position.dart';
import '../../core/utils/hex_math.dart';
import '../../core/utils/scoring.dart';
import '../validators/placement_validator.dart';
import 'widgets/hex_grid_painter.dart';
import 'controllers/game_controller.dart';

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  final TransformationController _boardController = TransformationController();
  Size _lastFitContent = Size.zero;
  bool _gameOverShown = false;

  @override
  void dispose() {
    _boardController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.read(gameControllerProvider.notifier);
    final state = ref.watch(gameControllerProvider);
    final hexSize = GameConstants.getHexSize(context);

    final tentativeTile = controller.tentativeTile;

    // Позиции для отрисовки (все занятые + все пустые соседи)
    final allPositions = <HexPosition, bool>{};
    if (state.board.isNotEmpty) {
      for (final pos in state.board.keys) {
        allPositions[pos] = false;
        for (final neighbor in pos.neighbors) {
          if (!state.board.containsKey(neighbor)) {
            allPositions[neighbor] = true;
          }
        }
      }
    } else {
      allPositions[const HexPosition(0, 0)] = true;
    }

    // Ниши
    final niches = PlacementValidator.findNiches(state.board);

    // Позиции для тапа
    Set<HexPosition> tapPositions;
    if (state.currentStep == TurnStep.freeMove) {
      tapPositions = allPositions.entries
          .where((e) => e.value)
          .map((e) => e.key)
          .toSet();
    } else {
      tapPositions = niches;
    }

    // Сообщение об ошибке
    if (controller.errorMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (controller.errorMessage != null && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(controller.errorMessage!),
              backgroundColor: Colors.red.shade700,
              behavior: SnackBarBehavior.floating,
            ),
          );
          controller.errorMessage = null;
        }
      });
    }

    // Game over
    if (state.phase == GamePhase.ended && !_gameOverShown) {
      _gameOverShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          _showGameOver(context, state);
        }
      });
    }

    final stepLabels = {
      TurnStep.nicheFill1: 'Заполнение ниш (I)',
      TurnStep.freeMove: 'Свободный ход (II)',
      TurnStep.nicheFill2: 'Заполнение ниш (III)',
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Тантрикс', style: TextStyle(fontFamily: 'Orientir')),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // ИНДИКАТОР БАНКА + ШАГ + ОЧКИ
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            color: Colors.brown.shade800,
            child: Column(
              children: [
                Row(
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.shopping_bag,
                            color: Colors.white, size: 20),
                        const SizedBox(width: 6),
                        Text(
                          'Банк: ${state.bank.length}',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${state.currentPlayer.name}: ${stepLabels[state.currentStep]}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Colors.amber, fontSize: 13),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Ход: ${state.turnNumber}',
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (final p in state.players) ...[
                      if (p.color != null) ...[
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: p.displayColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            '${p.name}: ${Scoring.scoreForColor(p.color!, state.board)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: p.displayColor,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                      ],
                    ],
                  ],
                ),
              ],
            ),
          ),

          // ИГРОВОЕ ПОЛЕ
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final viewport =
                    Size(constraints.maxWidth, constraints.maxHeight);

                // Границы кластера из всех позиций (занятых и пустых соседей)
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
                if (tentativeTile != null) {
                  include(tentativeTile.position);
                }

                final contentW = (maxX - minX) + 2 * hexSize;
                final contentH =
                    (maxY - minY) + 2 * hexSize * GameConstants.tileAspectRatio;
                final childW = max(viewport.width, contentW);
                final childH = max(viewport.height, contentH);

                // Начало координат сетки в холсте: центр кластера = центр холста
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
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (details) {
                      final localPos = details.localPosition - contentOrigin;
                      final hexPos = HexMath.fromPixel(
                        localPos.dx,
                        localPos.dy,
                        hexSize,
                      );
                      if (tapPositions.contains(hexPos)) {
                        controller.onHexTap(hexPos);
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
                            ...state.board.entries.map((entry) {
                              final pixel =
                                  HexMath.toPixel(entry.key, hexSize);
                              return Positioned(
                                left: contentOrigin.dx + pixel.x,
                                top: contentOrigin.dy + pixel.y,
                                child: Transform.translate(
                                  offset: Offset(
                                    -hexSize,
                                    -hexSize *
                                        GameConstants.tileAspectRatio,
                                  ),
                                  child: _buildTileWidget(
                                    entry.value,
                                    hexSize * 2,
                                    context,
                                  ),
                                ),
                              );
                            }),
                            if (tentativeTile != null)
                              Positioned(
                                left: contentOrigin.dx +
                                    HexMath.toPixel(
                                            tentativeTile.position, hexSize)
                                        .x,
                                top: contentOrigin.dy +
                                    HexMath.toPixel(
                                            tentativeTile.position, hexSize)
                                        .y,
                                child: Transform.translate(
                                  offset: Offset(
                                    -hexSize,
                                    -hexSize *
                                        GameConstants.tileAspectRatio,
                                  ),
                                  child: Opacity(
                                    opacity: 0.8,
                                    child: _buildTileWidget(
                                      tentativeTile,
                                      hexSize * 2,
                                      context,
                                    ),
                                  ),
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

          // РУКА ИГРОКА
          SafeArea(
            top: false,
            child: Container(
              height: 148,
              color: Colors.grey.shade900,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, handConstraints) {
                        final handWidth = handConstraints.maxWidth;
                        return SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(minWidth: handWidth),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                ...List.generate(
                                    state.currentHand.length, (index) {
                                  final isSelected =
                                      controller.selectedHandIndex == index;
                                  final tile = state.currentHand[index];
                                  final colorsString = tile.edges
                                      .map((e) =>
                                          e.name.substring(0, 1).toUpperCase())
                                      .join('');
                                  final tooltipText =
                                      'Фишка #${tile.number}\nСхема: ${tile.scheme}\nЦвета: $colorsString';

                                  return Tooltip(
                                    message: tooltipText,
                                    waitDuration:
                                        const Duration(milliseconds: 300),
                                    preferBelow: false,
                                    child: GestureDetector(
                                      onTap: () =>
                                          controller.selectTile(index),
                                      child: MouseRegion(
                                        cursor: SystemMouseCursors.click,
                                        child: Container(
                                          margin: const EdgeInsets.symmetric(
                                              horizontal: 4),
                                          padding: const EdgeInsets.all(4),
                                          decoration: BoxDecoration(
                                            color: isSelected
                                                ? Colors.amber.shade100
                                                : Colors.transparent,
                                            border: Border.all(
                                              color: isSelected
                                                  ? Colors.amber
                                                  : Colors.grey.shade700,
                                              width: isSelected ? 3 : 1,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            boxShadow: isSelected
                                                ? [
                                                    BoxShadow(
                                                      color: Colors.amber
                                                          .withValues(
                                                              alpha: 0.5),
                                                      blurRadius: 8,
                                                      spreadRadius: 2,
                                                    ),
                                                  ]
                                                : null,
                                          ),
                                          child: SizedBox(
                                            width: 90,
                                            height: 80,
                                            child: Image.asset(
                                              tile.assetPath,
                                              fit: BoxFit.contain,
                                              errorBuilder: (context, error,
                                                      stackTrace) =>
                                                  Container(
                                                color: Colors.blue.shade200,
                                                child: Center(
                                                  child: Text(
                                                    '${tile.number}',
                                                    style: const TextStyle(
                                                      fontSize: 20,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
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
                  const SizedBox(width: 8),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.rotate_right,
                          color: Colors.white,
                          size: 24,
                        ),
                        padding: EdgeInsets.zero,
                        constraints:
                            const BoxConstraints(minWidth: 40, minHeight: 36),
                        onPressed: controller.rotateTentativeTile,
                      ),
                      const SizedBox(height: 2),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ElevatedButton(
                            onPressed: controller.confirmMove,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(40, 30),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              visualDensity: VisualDensity.compact,
                            ),
                            child: const Text('OK',
                                style: TextStyle(fontSize: 13)),
                          ),
                          const SizedBox(width: 4),
                          ElevatedButton(
                            onPressed: controller.cancelMove,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(40, 30),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              visualDensity: VisualDensity.compact,
                            ),
                            child: const Text('X',
                                style: TextStyle(fontSize: 13)),
                          ),
                        ],
                      ),
                      if (!state.currentPlayer.isAI) ...[
                        const SizedBox(height: 2),
                        ElevatedButton(
                          onPressed: controller.skipStep,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey.shade600,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(48, 24),
                            padding:
                                const EdgeInsets.symmetric(horizontal: 10),
                            visualDensity: VisualDensity.compact,
                          ),
                          child: const Text('Skip',
                              style: TextStyle(fontSize: 11)),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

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

  void _showGameOver(BuildContext context, GameState state) {
    final scores = state.players
        .where((p) => p.color != null)
        .map((p) => MapEntry(p, Scoring.scoreForColor(p.color!, state.board)))
        .toList();
    if (scores.isEmpty) return;
    scores.sort((a, b) => b.value.compareTo(a.value));
    final winner = scores.first.key;
    final isTie = scores.length > 1 && scores[0].value == scores[1].value;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Игра окончена'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Все фишки разложены.\nХодов сыграно: ${state.turnNumber}'),
            const SizedBox(height: 16),
            for (final entry in scores) ...[
              Row(
                children: [
                  Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: entry.key.displayColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text('${entry.key.name}: ${entry.value} очков',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: entry.key.displayColor,
                        fontSize: 16,
                      )),
                ],
              ),
              const SizedBox(height: 8),
            ],
            const Divider(),
            Text(
              isTie ? 'Ничья!' : 'Победил ${winner.name}!',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pop();
            },
            child: const Text('В меню'),
          ),
        ],
      ),
    );
  }

  Widget _buildTileWidget(
    BoardTile boardTile,
    double widthSize,
    BuildContext context,
  ) {
    final heightSize = widthSize * GameConstants.tileAspectRatio;

    final colorsString = boardTile.tile.edges
        .map((e) => e.name.substring(0, 1).toUpperCase())
        .join('');

    final infoText = [
      'Фишка #${boardTile.tile.number}',
      'Схема: ${boardTile.tile.scheme}',
      'Цвета: $colorsString',
      'Поворот: ${boardTile.rotation * 60}°',
    ].join('\n');

    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text(infoText, style: const TextStyle(fontSize: 14)),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.grey.shade800,
          ),
        );
      },
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Transform.rotate(
          angle: boardTile.rotation * (pi / 3),
          alignment: Alignment.center,
          child: SizedBox(
            width: widthSize,
            height: heightSize,
            child: Image.asset(
              boardTile.tile.assetPath,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => Container(
                color: Colors.blue.shade200,
                child: Center(
                  child: Text(
                    '${boardTile.tile.number}',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
