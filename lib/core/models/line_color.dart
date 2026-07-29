/// Цвета линий на фишках Тантрикса
enum LineColor {
  yellow,
  red,
  blue,
  green;

  /// Парсинг из символа в строке цвета (Y/R/B/G)
  static LineColor fromChar(String c) {
    switch (c.toUpperCase()) {
      case 'Y':
        return LineColor.yellow;
      case 'R':
        return LineColor.red;
      case 'B':
        return LineColor.blue;
      case 'G':
        return LineColor.green;
      default:
        throw ArgumentError('Неизвестный цвет линии: $c');
    }
  }

  /// Символьное представление
  String get char {
    switch (this) {
      case LineColor.yellow:
        return 'Y';
      case LineColor.red:
        return 'R';
      case LineColor.blue:
        return 'B';
      case LineColor.green:
        return 'G';
    }
  }
}

/// Цвет номера фишки (включая белый для фишек 44-56)
enum TileNumberColor {
  yellow,
  red,
  blue,
  green,
  white;

  static TileNumberColor fromChar(String c) {
    switch (c.toUpperCase()) {
      case 'Y':
        return TileNumberColor.yellow;
      case 'R':
        return TileNumberColor.red;
      case 'B':
        return TileNumberColor.blue;
      case 'G':
        return TileNumberColor.green;
      case 'W':
        return TileNumberColor.white;
      default:
        throw ArgumentError('Неизвестный цвет номера: $c');
    }
  }
}