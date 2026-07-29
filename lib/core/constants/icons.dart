import 'package:flutter/material.dart';

/// Иконки из Font Awesome 7 Free-Solid-900.otf
class AppIcons {
  AppIcons._();

  static const _fontFamily = 'FontAwesome';

  // Навигация
  static const IconData play = IconData(0xf04b, fontFamily: _fontFamily);
  static const IconData puzzle = IconData(0xf12e, fontFamily: _fontFamily);
  static const IconData book = IconData(0xf02d, fontFamily: _fontFamily);
  static const IconData settings = IconData(0xf013, fontFamily: _fontFamily);
  static const IconData info = IconData(0xf05a, fontFamily: _fontFamily);
  static const IconData signOut = IconData(0xf2f5, fontFamily: _fontFamily);

  // Настройки
  static const IconData sun = IconData(0xf185, fontFamily: _fontFamily);
  static const IconData moon = IconData(0xf186, fontFamily: _fontFamily);
  static const IconData volumeUp = IconData(0xf028, fontFamily: _fontFamily);
  static const IconData volumeMute = IconData(0xf6a9, fontFamily: _fontFamily);
  static const IconData trophy = IconData(0xf091, fontFamily: _fontFamily);

  // Игра
  static const IconData rotateLeft = IconData(0xf2ea, fontFamily: _fontFamily);
  static const IconData rotateRight = IconData(0xf2f9, fontFamily: _fontFamily);
  static const IconData check = IconData(0xf00c, fontFamily: _fontFamily);
  static const IconData times = IconData(0xf00d, fontFamily: _fontFamily);
  static const IconData help = IconData(0xf128, fontFamily: _fontFamily);
  static const IconData arrowLeft = IconData(0xf060, fontFamily: _fontFamily);
  static const IconData arrowRight = IconData(0xf061, fontFamily: _fontFamily);

  // Цвета (для счётчиков)
  static const IconData circle = IconData(0xf111, fontFamily: _fontFamily);
}