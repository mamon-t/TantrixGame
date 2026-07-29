import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/icons.dart';
import '../../core/providers/settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Настройки',
          style: TextStyle(fontFamily: 'Orientir', fontSize: 24),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Тема
          _SettingsCard(
            title: 'Тема оформления',
            icon: settings.themeMode == ThemeMode.light
                ? AppIcons.sun
                : AppIcons.moon,
            child: Switch(
              value: settings.themeMode == ThemeMode.dark,
              onChanged: (_) => ref.read(settingsProvider.notifier).toggleTheme(),
              activeColor: Colors.amber,
            ),
            subtitle: settings.themeMode == ThemeMode.light
                ? 'Светлая тема'
                : 'Тёмная тема',
          ),

          const SizedBox(height: 16),

          // Звук
          _SettingsCard(
            title: 'Звуковые эффекты',
            icon: settings.soundEnabled ? AppIcons.volumeUp : AppIcons.volumeMute,
            child: Switch(
              value: settings.soundEnabled,
              onChanged: (_) => ref.read(settingsProvider.notifier).toggleSound(),
              activeColor: Colors.amber,
            ),
            subtitle: settings.soundEnabled ? 'Включены' : 'Выключены',
          ),

          const SizedBox(height: 16),

          // Сложность AI
          _SettingsCard(
            title: 'Уровень сложности AI',
            icon: AppIcons.trophy,
            child: DropdownButton<DifficultyLevel>(
              value: settings.difficulty,
              onChanged: (value) {
                if (value != null) {
                  ref.read(settingsProvider.notifier).setDifficulty(value);
                }
              },
              items: DifficultyLevel.values.map((level) {
                return DropdownMenuItem(
                  value: level,
                  child: Text(_difficultyLabel(level)),
                );
              }).toList(),
            ),
            subtitle: _difficultyLabel(settings.difficulty),
          ),
        ],
      ),
    );
  }

  String _difficultyLabel(DifficultyLevel level) {
    switch (level) {
      case DifficultyLevel.easy:
        return 'Лёгкий';
      case DifficultyLevel.medium:
        return 'Средний';
      case DifficultyLevel.hard:
        return 'Сложный';
    }
  }
}

class _SettingsCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Widget child;

  const _SettingsCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, size: 32, color: Colors.amber.shade700),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            child,
          ],
        ),
      ),
    );
  }
}