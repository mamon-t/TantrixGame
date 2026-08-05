import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tantrix_game/core/constants/game_constants.dart';
import 'package:tantrix_game/core/models/board_tile.dart';
import 'package:tantrix_game/core/models/game_state.dart';
import 'package:tantrix_game/core/models/hex_position.dart';
import 'package:tantrix_game/core/models/line_color.dart';
import 'package:tantrix_game/core/models/player.dart';
import 'package:tantrix_game/core/models/tile.dart';
import 'package:tantrix_game/core/utils/hex_math.dart';
import 'package:tantrix_game/features/game/controllers/game_controller.dart';
import 'package:tantrix_game/features/game/game_screen.dart';

class _TestGameController extends GameController {
  _TestGameController() : super(playerColor: LineColor.red);

  void replaceState(GameState s) => state = s;
}

Tile _tile(int n, String scheme) => Tile(
      number: n,
      numberColor: TileNumberColor.white,
      scheme: scheme,
      edges: List.generate(6, (i) => LineColor.fromChar(scheme[i])),
      assetPath: 'images/tile_$n.png',
    );

/// Поле — длинная линия вправо: кластер сильно несимметричен (minX=0, maxX>>0).
GameState _bigBoardState() {
  final players = [
    Player(name: 'Игрок', type: PlayerType.human, index: 0, color: LineColor.red),
    Player(name: 'AI', type: PlayerType.ai, index: 1, color: LineColor.blue),
  ];
  final board = <HexPosition, BoardTile>{};
  for (var i = 0; i < 20; i++) {
    board[HexPosition(i, 0)] = BoardTile(
      tile: _tile(1 + i, 'RRRBBB'),
      position: HexPosition(i, 0),
      rotation: 0,
    );
  }
  return GameState(
    players: players,
    bank: const [],
    hands: [
      List.generate(6, (i) => _tile(30 + i, 'RRRBBB')),
      const [],
    ],
    board: board,
    currentPlayerIndex: 0,
    currentStep: TurnStep.freeMove,
    turnNumber: 1,
    moveHistory: [],
    phase: GamePhase.playing,
  );
}

void main() {
  testWidgets('ниши и пустые поля не выходят за видимую область экрана',
      (tester) async {
    // Телефонный размер окна: 360 x 780 логических пикселей.
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    final controller = _TestGameController();
    controller.replaceState(_bigBoardState());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [gameControllerProvider.overrideWith((ref) => controller)],
        child: const MaterialApp(home: GameScreen()),
      ),
    );
    await tester.pumpAndSettle();
    // Даём сработать возможному отложенному ходу AI из конструктора контроллера.
    await tester.pump(const Duration(milliseconds: 500));

    final viewer =
        tester.widget<InteractiveViewer>(find.byType(InteractiveViewer));
    final matrix = viewer.transformationController!.value;
    final viewportSize = tester.getSize(find.byType(InteractiveViewer));
    final hexSize = GameConstants.getHexSize(
        tester.element(find.byType(GameScreen)));

    final board = controller.state.board;

    // Все пустые соседи (позиции для тапа) — и среди них ниши.
    final emptyPositions = <HexPosition>{};
    for (final pos in board.keys) {
      for (final nb in pos.neighbors) {
        if (!board.containsKey(nb)) emptyPositions.add(nb);
      }
    }
    expect(emptyPositions.isNotEmpty, isTrue);

    // Границы кластера и начало координат — те же формулы, что в GameScreen.
    var minX = 0.0, maxX = 0.0, minY = 0.0, maxY = 0.0;
    var first = true;
    for (final pos in {...board.keys, ...emptyPositions}) {
      final px = HexMath.toPixel(pos, hexSize);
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
    final contentW = (maxX - minX) + 2 * hexSize;
    final contentH =
        (maxY - minY) + 2 * hexSize * GameConstants.tileAspectRatio;
    final childW = max(viewportSize.width, contentW);
    final childH = max(viewportSize.height, contentH);
    final contentOrigin = Offset(
      childW / 2 - (minX + maxX) / 2,
      childH / 2 - (minY + maxY) / 2,
    );

    final scale = matrix.entry(0, 0);
    final tx = matrix.getTranslation().x;
    final ty = matrix.getTranslation().y;

    // Масштаб должен быть применён (контент больше экрана).
    expect(scale, lessThan(1.0), reason: 'Поле должно быть вписано в экран');

    final aspect = GameConstants.tileAspectRatio;
    for (final pos in emptyPositions) {
      final px = HexMath.toPixel(pos, hexSize);
      final child = contentOrigin + Offset(px.x, px.y);
      final sx = child.dx * scale + tx;
      final sy = child.dy * scale + ty;

      expect(sx - hexSize * scale, greaterThanOrEqualTo(-0.5),
          reason: 'Позиция $pos выходит за левый край экрана');
      expect(sx + hexSize * scale, lessThanOrEqualTo(viewportSize.width + 0.5),
          reason: 'Позиция $pos выходит за правый край экрана');
      expect(sy - hexSize * aspect * scale, greaterThanOrEqualTo(-0.5),
          reason: 'Позиция $pos выходит за верхний край экрана');
      expect(sy + hexSize * aspect * scale,
          lessThanOrEqualTo(viewportSize.height + 0.5),
          reason: 'Позиция $pos выходит за нижний край экрана');
    }
  });

  testWidgets('тап по крайней правой пустой клетке ставит туда фишку',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    final controller = _TestGameController();
    controller.replaceState(_bigBoardState());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [gameControllerProvider.overrideWith((ref) => controller)],
        child: const MaterialApp(home: GameScreen()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 500));

    final viewer =
        tester.widget<InteractiveViewer>(find.byType(InteractiveViewer));
    final matrix = viewer.transformationController!.value;
    final viewportSize = tester.getSize(find.byType(InteractiveViewer));
    final hexSize = GameConstants.getHexSize(
        tester.element(find.byType(GameScreen)));

    // Крайняя правая пустая клетка — (20, 0).
    const target = HexPosition(20, 0);

    final px = HexMath.toPixel(target, hexSize);
    // Повторяем вычисление origin (см. GameScreen).
    final board = controller.state.board;
    var minX = 0.0, maxX = 0.0, minY = 0.0, maxY = 0.0;
    var first = true;
    final emptyPositions = <HexPosition>{};
    for (final pos in board.keys) {
      for (final nb in pos.neighbors) {
        if (!board.containsKey(nb)) emptyPositions.add(nb);
      }
    }
    for (final pos in {...board.keys, ...emptyPositions}) {
      final p = HexMath.toPixel(pos, hexSize);
      if (first) {
        minX = maxX = p.x;
        minY = maxY = p.y;
        first = false;
      } else {
        minX = min(minX, p.x);
        maxX = max(maxX, p.x);
        minY = min(minY, p.y);
        maxY = max(maxY, p.y);
      }
    }
    final contentW = (maxX - minX) + 2 * hexSize;
    final contentH =
        (maxY - minY) + 2 * hexSize * GameConstants.tileAspectRatio;
    final childW = max(viewportSize.width, contentW);
    final childH = max(viewportSize.height, contentH);
    final contentOrigin = Offset(
      childW / 2 - (minX + maxX) / 2,
      childH / 2 - (minY + maxY) / 2,
    );

    final scale = matrix.entry(0, 0);
    final tx = matrix.getTranslation().x;
    final ty = matrix.getTranslation().y;
    final sx = (contentOrigin.dx + px.x) * scale + tx;
    final sy = (contentOrigin.dy + px.y) * scale + ty;

    final topLeft = tester.getTopLeft(find.byType(InteractiveViewer));

    controller.selectedHandIndex = 0;
    await tester.tapAt(topLeft + Offset(sx, sy));
    await tester.pump();

    expect(controller.tentativeTile, isNotNull);
    expect(controller.tentativeTile!.position, target);
  });
}
