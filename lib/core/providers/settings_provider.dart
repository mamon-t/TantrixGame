import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum DifficultyLevel { easy, medium, hard }

class SettingsState {
  final ThemeMode themeMode;
  final bool soundEnabled;
  final DifficultyLevel difficulty;

  const SettingsState({
    this.themeMode = ThemeMode.light,
    this.soundEnabled = true,
    this.difficulty = DifficultyLevel.medium,
  });

  SettingsState copyWith({
    ThemeMode? themeMode,
    bool? soundEnabled,
    DifficultyLevel? difficulty,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      difficulty: difficulty ?? this.difficulty,
    );
  }
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  SharedPreferences? _prefs;

  SettingsNotifier() : super(const SettingsState()) {
    _load();
  }

  Future<void> _load() async {
    _prefs = await SharedPreferences.getInstance();
    state = SettingsState(
      themeMode: switch (_prefs!.getString('themeMode')) {
        'dark' => ThemeMode.dark,
        'light' => ThemeMode.light,
        _ => ThemeMode.light,
      },
      soundEnabled: _prefs!.getBool('soundEnabled') ?? true,
      difficulty: switch (_prefs!.getString('difficulty')) {
        'easy' => DifficultyLevel.easy,
        'hard' => DifficultyLevel.hard,
        _ => DifficultyLevel.medium,
      },
    );
  }

  Future<void> _save() async {
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setString('themeMode', state.themeMode.name);
    await _prefs!.setBool('soundEnabled', state.soundEnabled);
    await _prefs!.setString('difficulty', state.difficulty.name);
  }

  Future<void> toggleTheme() async {
    state = state.copyWith(
      themeMode:
          state.themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light,
    );
    await _save();
  }

  Future<void> toggleSound() async {
    state = state.copyWith(soundEnabled: !state.soundEnabled);
    await _save();
  }

  Future<void> setDifficulty(DifficultyLevel level) async {
    state = state.copyWith(difficulty: level);
    await _save();
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, SettingsState>(
  (ref) => SettingsNotifier(),
);
