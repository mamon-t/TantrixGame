import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tantrix_game/app.dart';

void main() {
  testWidgets('Приложение загружается и отображает меню', (WidgetTester tester) async {
    // Запускаем приложение с обязательной обёрткой ProviderScope
    await tester.pumpWidget(
      const ProviderScope(
        child: TantrixApp(),
      ),
    );

    // 1. Проверяем, что на экране есть поле ввода текста (TextField)
    expect(find.byType(TextField), findsOneWidget, 
        reason: 'Поле ввода имени должно присутствовать на экране меню');
    
    // 2. Проверяем, что на экране есть кнопки (ElevatedButton)
    expect(find.byType(ElevatedButton), findsWidgets, 
        reason: 'Кнопки меню должны присутствовать на экране');
  });
}