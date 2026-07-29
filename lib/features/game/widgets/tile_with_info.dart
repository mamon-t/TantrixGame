import 'dart:math';
import 'package:flutter/material.dart';
import '../../../core/models/board_tile.dart';

/// Виджет фишки с подсказкой по клику/наведению.
/// Работает одинаково на десктопе (hover) и мобилке (long-press).
class TileWithInfo extends StatelessWidget {
  final BoardTile boardTile;
  final double width;

  const TileWithInfo({
    super.key,
    required this.boardTile,
    required this.width,
  });

  @override
  Widget build(BuildContext context) {
    final height = width * (160.0 / 180.0);
    final colorsString = boardTile.tile.edges
        .map((e) => e.name.substring(0, 1).toUpperCase())
        .join('');

    final infoText = [
      'Фишка #${boardTile.tile.number}',
      'Схема: ${boardTile.tile.scheme}',
      'Цвета: $colorsString',
      'Поворот: ${boardTile.rotation * 60}°',
    ].join('\n');

    return Tooltip(
      message: infoText,
      waitDuration: const Duration(milliseconds: 400),
      showDuration: const Duration(seconds: 4),
      preferBelow: false,
      textStyle: const TextStyle(fontSize: 13, color: Colors.white),
      decoration: BoxDecoration(
        color: Colors.grey.shade900,
        borderRadius: BorderRadius.circular(6),
      ),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(infoText),
                duration: const Duration(seconds: 2),
                behavior: SnackBarBehavior.floating,
                backgroundColor: Colors.grey.shade800,
              ),
            );
          },
          child: Transform.rotate(
            angle: boardTile.rotation * (pi / 3),
            alignment: Alignment.center,
            child: SizedBox(
              width: width,
              height: height,
              child: Image.asset(
                boardTile.tile.assetPath,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Container(
                  color: Colors.blue.shade200,
                  child: Center(
                    child: Text('${boardTile.tile.number}',
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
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