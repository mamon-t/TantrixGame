import '../core/models/line_color.dart';
import '../core/models/tile.dart';

/// Все 56 фишек Тантрикса (данные из tiles.xlsx).
///
/// Фишки 57-64 (тройное пересечение) исключены.
class TilesData {
  TilesData._();

  static List<Tile> get allTiles => _tiles;

  static Tile getByNumber(int number) =>
      _tiles.firstWhere((t) => t.number == number);

  static Tile _t(int n, String cl, String scheme, String colors, String file) {
    return Tile(
      number: n,
      numberColor: TileNumberColor.fromChar(cl),
      scheme: scheme,
      edges: colors.split('').map(LineColor.fromChar).toList(),
      assetPath: 'images/$file',
    );
  }

  static final List<Tile> _tiles = [
    // === Жёлтый номер (Y) ===
    _t(1, 'Y', 'baacbc', 'RYYBRB', 'tile01.png'),
    _t(2, 'Y', 'caacbb', 'BYYBRR', 'tile02.png'),
    _t(3, 'Y', 'abbcca', 'YRRBBY', 'tile03.png'),
    _t(9, 'Y', 'bcabac', 'RBYRYB', 'tile09.png'),
    _t(12, 'Y', 'cbbaca', 'BRRYBY', 'tile12.png'),
    _t(17, 'Y', 'cbbaca', 'RYYGRG', 'tile17.png'),
    _t(20, 'Y', 'accbab', 'GRRYGY', 'tile20.png'),
    _t(21, 'Y', 'baaccb', 'YGGRRY', 'tile21.png'),
    _t(22, 'Y', 'abbacc', 'GYYGRR', 'tile22.png'),
    _t(23, 'Y', 'abbcca', 'GYYRRG', 'tile23.png'),
    _t(31, 'Y', 'abbacc', 'YGGRYR', 'tile31.png'),

    // === Красный номер (R) ===
    _t(4, 'R', 'cabcba', 'BYRBRY', 'tile04.png'),
    _t(5, 'R', 'bccbaa', 'RBBRYY', 'tile05.png'),
    _t(10, 'R', 'caabcb', 'BYYRBR', 'tile10.png'),
    _t(11, 'R', 'abbcac', 'YRRBYB', 'tile11.png'),
    _t(15, 'R', 'bccbaa', 'RGGRYY', 'tile15.png'),
    _t(16, 'R', 'abbacc', 'YRRYGG', 'tile16.png'),
    _t(18, 'R', 'caabcb', 'GYYRGR', 'tile18.png'),
    _t(19, 'R', 'abbcac', 'YRRGYG', 'tile19.png'),
    _t(24, 'R', 'bccbaa', 'BGGBRR', 'tile24.png'),
    _t(25, 'R', 'baaccb', 'BRRGGB', 'tile25.png'),
    _t(26, 'R', 'caacbb', 'GRRGBB', 'tile26.png'),
    _t(27, 'R', 'caabcb', 'GRRBGB', 'tile27.png'),
    _t(28, 'R', 'abbcca', 'RBBGGR', 'tile28.png'),
    _t(29, 'R', 'baacbc', 'BRRGBG', 'tile29.png'),
    _t(30, 'R', 'abbacc', 'RBBRGG', 'tile30.png'),

    // === Синий номер (B) ===
    _t(6, 'B', 'abcacb', 'YRBYBR', 'tile06.png'),
    _t(7, 'B', 'bccaba', 'RBBYRY', 'tile07.png'),
    _t(8, 'B', 'accbab', 'YBBRYR', 'tile08.png'),
    _t(13, 'B', 'abbacc', 'YRRYBB', 'tile13.png'),
    _t(14, 'B', 'baaccb', 'RYYBBR', 'tile14.png'),
    _t(39, 'B', 'cabcba', 'GRBGBR', 'tile39.png'),
    _t(40, 'B', 'bcabac', 'BGRBRG', 'tile40.png'),
    _t(41, 'B', 'accbab', 'RGGBRB', 'tile41.png'),
    _t(42, 'B', 'abcacb', 'RBGRGB', 'tile42.png'),
    _t(43, 'B', 'baaccb', 'GBBYYG', 'tile43.png'),

    // === Зелёный номер (G) ===
    _t(32, 'G', 'abcacb', 'GYRGRY', 'tile32.png'),
    _t(33, 'G', 'caabcb', 'RGGYRY', 'tile33.png'),
    _t(34, 'G', 'cabcba', 'RGYRYG', 'tile34.png'),
    _t(35, 'G', 'bcabac', 'YRGYGR', 'tile35.png'),
    _t(36, 'G', 'bccaba', 'BGGRBR', 'tile36.png'),
    _t(37, 'G', 'abbcac', 'RBBGRG', 'tile37.png'),
    _t(38, 'G', 'cbbaca', 'GBBRGR', 'tile38.png'),
    _t(45, 'G', 'abbcca', 'YBBGGY', 'tile45.png'),
    _t(46, 'G', 'cbbaca', 'YGGBYB', 'tile46.png'),
    _t(47, 'G', 'caacbb', 'YBBYGG', 'tile47.png'),

    // === Белый номер (W) — фишки 44, 48-56 ===
    _t(44, 'W', 'abcacb', 'YBGYGB', 'tile44.png'),
    _t(48, 'W', 'abbacc', 'BGGBYY', 'tile48.png'),
    _t(49, 'W', 'bccbaa', 'GYYGBB', 'tile49.png'),
    _t(50, 'W', 'abcacb', 'BGYBYG', 'tile50.png'),
    _t(51, 'W', 'bcabac', 'GYBGBY', 'tile51.png'),
    _t(52, 'W', 'abbcac', 'BGGYBY', 'tile52.png'),
    _t(53, 'W', 'accbab', 'BYYGBG', 'tile53.png'),
    _t(54, 'W', 'bccaba', 'GYYBGB', 'tile54.png'),
    _t(55, 'W', 'abbcac', 'YBBGYG', 'tile55.png'),
    _t(56, 'W', 'baacbc', 'GBBYGY', 'tile56.png'),
  ];
}
