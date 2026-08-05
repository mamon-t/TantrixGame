import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/icons.dart';
import '../../core/models/line_color.dart';
import '../../core/providers/player_provider.dart';
import '../settings/settings_screen.dart';
import '../rules/rules_screen.dart';
import '../about/about_screen.dart';
import '../game/controllers/game_controller.dart';
import '../game/game_screen.dart';
import '../puzzle/puzzle_screen.dart';

class MenuScreen extends ConsumerStatefulWidget {
  const MenuScreen({super.key});

  @override
  ConsumerState<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends ConsumerState<MenuScreen> {
  late TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: ref.read(playerNameProvider));
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _pickColorAndStart() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Выберите цвет'),
        content: const Text('За какой цвет будете играть?'),
        actions: [
          for (final c in LineColor.values)
            TextButton(
              onPressed: () {
                ref.read(playerColorProvider.notifier).state = c;
                Navigator.of(ctx).pop();
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const GameScreen()),
                );
              },
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: _colorFromLine(c),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(c.name),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Color _colorFromLine(LineColor c) {
    switch (c) {
      case LineColor.red:
        return Colors.red;
      case LineColor.blue:
        return Colors.blue;
      case LineColor.yellow:
        return Colors.amber;
      case LineColor.green:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('images/page_background.png'),
            fit: BoxFit.none,
            repeat: ImageRepeat.repeat,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Логотип
                  Image.asset(
                    'images/logo.jpg',
                    height: 140,
                    errorBuilder: (_, _, _) => const Text(
                      'ТАНТРИКС',
                      style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Orientir',
                        color: Colors.amber,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Имя игрока
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 360),
                    child: SizedBox(
                      width: double.infinity,
                      child: TextField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          //labelText: 'Ваше имя',
                          filled: true,
                          fillColor: Colors.white.withValues(alpha: 0.9),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          prefixIcon: const Icon(Icons.person),
                        ),
                        onChanged: (v) =>
                            ref.read(playerNameProvider.notifier).state = v,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Кнопки меню
                  _menuButton('Играть', AppIcons.play, () {
                    _pickColorAndStart();
                  }),
                  _menuButton('Пасьянсы', AppIcons.puzzle, () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const PuzzleScreen()),
                    );
                  }),
                  _menuButton('Правила', AppIcons.book, () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const RulesScreen(),
                      ),
                    );
                  }),
                  _menuButton('Настройки', AppIcons.settings, () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SettingsScreen(),
                      ),
                    );
                  }),
                  _menuButton('О нас', AppIcons.info, () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AboutScreen(),
                      ),
                    );
                  }),
                  _menuButton('Выход', AppIcons.signOut, () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('До свидания!')),
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _menuButton(String label, IconData icon, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton.icon(
            icon: Icon(icon, size: 24),
            label: Text(label, style: const TextStyle(fontSize: 18)),
            onPressed: onTap,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber.shade700,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 4,
            ),
          ),
        ),
      ),
    );
  }
}
