import 'package:flutter/material.dart';
import 'line_color.dart';

enum PlayerType { human, ai }

class Player {
  final String name;
  final PlayerType type;
  final int index;
  final LineColor? color;

  const Player({
    required this.name,
    required this.type,
    required this.index,
    this.color,
  });

  bool get isHuman => type == PlayerType.human;
  bool get isAI => type == PlayerType.ai;

  Color get displayColor {
    switch (color) {
      case LineColor.red:
        return Colors.red;
      case LineColor.blue:
        return Colors.blue;
      case LineColor.yellow:
        return Colors.amber;
      case LineColor.green:
        return Colors.green;
      case null:
        return Colors.grey;
    }
  }

  Player copyWith({LineColor? color}) => Player(
        name: name,
        type: type,
        index: index,
        color: color ?? this.color,
      );

  @override
  String toString() => 'Player($name, ${type.name}, color: $color)';
}