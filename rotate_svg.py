#!/usr/bin/env python3
"""
Улучшенный скрипт для поворота SVG-фишек Тантрикса.
Корректно обрабатывает viewBox и сохраняет структуру.
"""

import os
import re
from pathlib import Path

# Настройки
SVG_DIR = "images"
OUTPUT_DIR = "images_rotated"
ROTATION_ANGLE = 30  # Угол поворота (против часовой)
SVG_SIZE = 200  # Размер SVG
CENTER = SVG_SIZE / 2  # Центр вращения (125, 125)

def rotate_svg_file(input_path: str, output_path: str, angle: float, center: float):
    """
    Поворачивает SVG, добавляя transform к существующим элементам.
    """
    with open(input_path, 'r', encoding='utf-8') as f:
        content = f.read()
    
    # Проверяем, есть ли уже viewBox
    viewBox_match = re.search(r'viewBox="([^"]+)"', content)
    if viewBox_match:
        viewBox = viewBox_match.group(1)
        parts = viewBox.split()
        if len(parts) == 4:
            x, y, width, height = map(float, parts)
            center_x = x + width / 2
            center_y = y + height / 2
        else:
            center_x = center_y = center
    else:
        # Если нет viewBox, используем центр по умолчанию
        center_x = center_y = center
        # Добавляем viewBox в тег svg
        content = re.sub(
            r'(<svg[^>]*)>',
            rf'\1 viewBox="0 0 {SVG_SIZE} {SVG_SIZE}">',
            content,
            count=1
        )
    
    # Находим все графические элементы (path, circle, rect, polygon, polyline, line)
    # которые нужно повернуть
    elements_to_rotate = []
    
    # Ищем открывающий тег svg
    svg_match = re.search(r'<svg[^>]*>', content)
    if not svg_match:
        raise ValueError(f"Не найден тег <svg> в {input_path}")
    
    # Ищем закрывающий тег svg
    svg_close_match = re.search(r'</svg\s*>', content)
    if not svg_close_match:
        raise ValueError(f"Не найден тег </svg> в {input_path}")
    
    # Извлекаем содержимое между <svg> и </svg>
    inner_content = content[svg_match.end():svg_close_match.start()]
    
    # Создаём группу для поворота
    transform_group = f'<g transform="rotate({angle}, {center_x}, {center_y})">\n'
    
    # Перемещаем всё содержимое (кроме defs и комментариев) в группу
    # Разделяем на части
    parts = []
    current_pos = 0
    
    # Находим все defs, комментарии и CDATA
    special_tags = re.finditer(r'(<defs[^>]*>.*?</defs>|<!--.*?-->|<!\[CDATA\[.*?\]\]>)', inner_content, re.DOTALL)
    
    for match in special_tags:
        if match.start() > current_pos:
            parts.append(('content', inner_content[current_pos:match.start()]))
        parts.append(('special', match.group(0)))
        current_pos = match.end()
    
    if current_pos < len(inner_content):
        parts.append(('content', inner_content[current_pos:]))
    
    # Собираем результат
    result = content[:svg_match.end()] + '\n'
    result += transform_group
    
    for part_type, part_content in parts:
        if part_type == 'content':
            # Удаляем лишние пробелы и переносы строк в начале/конце
            part_content = part_content.strip()
            if part_content:
                result += part_content + '\n'
        else:
            result += part_content + '\n'
    
    result += '</g>\n'
    result += content[svg_close_match.start():]
    
    with open(output_path, 'w', encoding='utf-8') as f:
        f.write(result)
    
    print(f"✓ {os.path.basename(input_path)} повёрнут на {angle}° (центр: {center_x}, {center_y})")

def main():
    # Создаём выходную папку
    Path(OUTPUT_DIR).mkdir(exist_ok=True)
    
    # Обрабатываем все SVG-файлы фишек
    svg_files = sorted(Path(SVG_DIR).glob("Tantrix_tile_*.svg"))
    
    if not svg_files:
        print(f"❌ SVG-файлы не найдены в папке {SVG_DIR}")
        print(f"💡 Проверьте, что файлы находятся в папке {SVG_DIR}/")
        return
    
    print(f"Найдено {len(svg_files)} SVG-файлов")
    print(f"Поворот на {ROTATION_ANGLE}° вокруг центра ({CENTER}, {CENTER})")
    print("-" * 50)
    
    success_count = 0
    error_count = 0
    
    for svg_file in svg_files:
        input_path = str(svg_file)
        output_path = os.path.join(OUTPUT_DIR, svg_file.name)
        
        try:
            rotate_svg_file(input_path, output_path, ROTATION_ANGLE, CENTER)
            success_count += 1
        except Exception as e:
            print(f"❌ Ошибка обработки {svg_file.name}: {e}")
            error_count += 1
    
    print("-" * 50)
    print(f"✅ Готово!")
    print(f"   Успешно обработано: {success_count}")
    print(f"   Ошибок: {error_count}")
    
    if success_count > 0:
        print(f"\n📁 Повёрнутые файлы сохранены в: {OUTPUT_DIR}/")
        print(f"\n💡 Следующие шаги:")
        print(f"   1. Откройте несколько файлов из {OUTPUT_DIR}/ в браузере")
        print(f"   2. Убедитесь, что фишки повёрнуты корректно")
        print(f"   3. Если всё верно, скопируйте файлы в {SVG_DIR}/")
        print(f"   4. Удалите компенсационный поворот из game_screen.dart")

if __name__ == "__main__":
    main()
