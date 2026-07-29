import 'package:flutter/material.dart';

/// Глобальные константы игры
class GameConstants {
  GameConstants._();

  /// Количество фишек в полном наборе
  static const int totalTiles = 56;

  /// Размер руки игрока
  static const int handSize = 6;

  /// Количество игроков (пока 2: человек + AI)
  static const int playerCount = 2;

  // Соотношение сторон фишки (высота / ширина)
  // PNG фишки: 180×160 пикселей
  static const double tileAspectRatio = 160.0 / 180.0;

  // Базовый размер гексагона (будет масштабироваться)
  static const double baseHexSize = 50.0;

  // Вычисляемый размер с учётом экрана
  static double getHexSize(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    // Для мобильных (ширина < 600px)
    if (screenWidth < 600) {
      return screenWidth / 10; // ~60-70px на маленьком экране
    }
    // Для планшетов (600-900px)
    else if (screenWidth < 900) {
      return screenWidth / 8; // ~80-100px
    }
    // Для десктопа (> 900px)
    else {
      return baseHexSize; // 50px
    }
  }

  /// Длительность показа баллона ошибки (сек)
  static const int errorBalloonDurationSec = 5;

  /// Максимальная глубина минимакса для Hard AI
  static const int aiMaxDepth = 3;
}
