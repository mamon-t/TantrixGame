import 'dart:math';
import 'package:flutter/material.dart';
import '../../../core/models/hex_position.dart';
import '../../../core/utils/hex_math.dart';

class HexGridPainter extends CustomPainter {
  final Map<HexPosition, bool> validPositions; // true = пусто (можно ставить), false = занято
  final Set<HexPosition> niches;
  final double hexSize;

  /// Точка в координатах холста, соответствующая позиции (0,0) сетки.
  /// По умолчанию — центр холста.
  final Offset? origin;

  HexGridPainter({
    required this.validPositions,
    required this.niches,
    required this.hexSize,
    this.origin,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = origin ?? Offset(size.width / 2, size.height / 2);
    final paint = Paint()
      ..color = Colors.grey.shade800
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final validPaint = Paint()
      ..color = Colors.amber.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;

    final nichePaint = Paint()
      ..color = Colors.red.withValues(alpha: 0.25)
      ..style = PaintingStyle.fill;

    final nicheBorderPaint = Paint()
      ..color = Colors.red.shade400
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    for (final entry in validPositions.entries) {
      final pos = entry.key;
      final pixel = HexMath.toPixel(pos, hexSize);
      final offset = Offset(center.dx + pixel.x, center.dy + pixel.y);

      final path = _createHexagonPath(offset, hexSize);

      // Подсветка валидных пустых мест
      if (entry.value) {
        canvas.drawPath(path, validPaint);
      }

      // Подсветка ниш
      if (niches.contains(pos)) {
        canvas.drawPath(path, nichePaint);
        canvas.drawPath(path, nicheBorderPaint);
      }

      // Контур гексагона
      canvas.drawPath(path, paint);
    }
  }

  Path _createHexagonPath(Offset center, double size) {
    final path = Path();
    // Flat-top hexagon
    for (int i = 0; i < 6; i++) {
      final angle = 2 * pi / 6 * i;
      final x = center.dx + size * cos(angle);
      final y = center.dy + size * sin(angle);
      if (i == 0) path.moveTo(x, y);
      else path.lineTo(x, y);
    }
    path.close();
    return path;
  }

  @override
  bool shouldRepaint(covariant HexGridPainter oldDelegate) {
    return oldDelegate.validPositions != validPositions ||
           oldDelegate.niches != niches ||
           oldDelegate.hexSize != hexSize ||
           oldDelegate.origin != origin;
  }
}