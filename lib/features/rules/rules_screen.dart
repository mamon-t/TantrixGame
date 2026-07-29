import 'package:flutter/material.dart';

class RulesScreen extends StatefulWidget {
  const RulesScreen({super.key});

  @override
  State<RulesScreen> createState() => _RulesScreenState();
}

class _RulesScreenState extends State<RulesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Правила',
          style: TextStyle(fontFamily: 'Orientir', fontSize: 24),
        ),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.amber.shade700,
          unselectedLabelColor: Colors.grey,
          indicatorColor: Colors.amber.shade700,
          // Убрали кастомный шрифт для табов — системный читается лучше
          tabs: const [
            Tab(text: 'Игра'),
            Tab(text: 'Solitaire'),
            Tab(text: 'Discovery'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _GameRulesTab(),
          _SolitaireRulesTab(),
          _DiscoveryRulesTab(),
        ],
      ),
    );
  }
}

class _GameRulesTab extends StatelessWidget {
  const _GameRulesTab();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Подготовка'),
          _bulletPoint('56 фишек в мешочке («банк»)'),
          _bulletPoint('Каждый тянет 1 фишку — у кого номер больше, тот ходит первым'),
          _bulletPoint('Все добирают до 6 фишек в руке (случайно)'),
          _bulletPoint('Фишки на руках открыты (видны всем)'),

          const SizedBox(height: 24),
          _sectionTitle('Ход игрока (3 ступени)'),

          _subTitle('I ступень: Заполнение ниш'),
          _bulletPoint('Ниша — пустое поле, окружённое фишками с трёх сторон'),
          _bulletPoint('Если у игрока есть подходящая фишка — нишу нужно закрыть'),
          _bulletPoint('После каждой фишки игрок добирает 1 из банка'),

          _subTitle('II ступень: Свободный ход'),
          _bulletPoint('Один свободный ход за очередь'),
          _bulletPoint('После этого снова добирает 1 фишку'),

          _subTitle('III ступень: Заполнение ниш'),
          _bulletPoint('Снова проверить и закрыть ниши'),

          const SizedBox(height: 24),
          _sectionTitle('Золотое Правило'),
          _bulletPoint('Цвета ВСЕХ стыкующихся фрагментов должны совпадать'),

          const SizedBox(height: 24),
          _sectionTitle('Три ограничения (пока есть фишки в банке)'),
          _bulletPoint('Нельзя создавать нишу с тремя линиями одного цвета'),
          _bulletPoint('Нельзя присоединять четвёртую фишку к трёхсторонней нише'),
          _bulletPoint('Нельзя ставить фишки в контролируемом ряду'),

          const SizedBox(height: 24),
          _sectionTitle('Подсчёт очков'),
          _bulletPoint('1 очко за фишку в самой длинной ЛИНИИ своего цвета'),
          _bulletPoint('2 очка за фишку в самом длинном КОЛЬЦЕ своего цвета'),
          _bulletPoint('В зачёт идёт один результат (что больше)'),
        ],
      ),
    );
  }
}

class _SolitaireRulesTab extends StatelessWidget {
  const _SolitaireRulesTab();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Цель'),
          _bulletPoint('Составить максимально длинную линию или петлю выбранного цвета из 14 фишек'),

          const SizedBox(height: 24),
          _sectionTitle('Правила'),
          _bulletPoint('Перемешать фишки 1-14, номерами вверх, в стопку'),
          _bulletPoint('Выбрать основной цвет'),
          _bulletPoint('Взять 2 верхние фишки, соединить по Золотому Правилу'),
          _bulletPoint('Каждая следующая фишка присоединяется к уже выставленным'),
          _bulletPoint('Ниша — пустое поле, окружённое 3+ фишками'),
          _bulletPoint('Если взятая фишка может закрыть нишу — обязана туда пойти'),

          const SizedBox(height: 24),
          _sectionTitle('Варианты'),
          _subTitle('I. Пасьянс с линиями'),
          _bulletPoint('Максимальная незамкнутая линия'),

          _subTitle('II. Пасьянс с петлями'),
          _bulletPoint('Максимальная замкнутая петля (сложнее)'),

          const SizedBox(height: 24),
          _sectionTitle('Вершина успеха'),
          _bulletPoint('Линия/петля из всех 14 фишек'),
          _bulletPoint('Решать должен игрок (AI не решает пасьянсы)'),
        ],
      ),
    );
  }
}

class _DiscoveryRulesTab extends StatelessWidget {
  const _DiscoveryRulesTab();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Правила'),
          _bulletPoint('Фишки номерами вверх'),
          _bulletPoint('Фишки 1, 2, 3 → одноцветная петля (замкнутая кривая)'),
          _bulletPoint('Смешать, добавить №4 → петля из 4 звеньев'),
          _bulletPoint('Цвет номера новой фишки = цвет собираемой петли'),
          _bulletPoint('Разъединить, добавить №5 → новая петля из 5 звеньев'),
          _bulletPoint('Добавлять по одной до №10'),
          _bulletPoint('Каждая петля — из ВСЕХ накопленных фишек'),

          const SizedBox(height: 24),
          _sectionTitle('Замечания'),
          _bulletPoint('Дырки (пустые поля, окружённые фишками) не разрешаются'),
          _bulletPoint('Из 10 фишек можно составить петлю любого цвета'),
          _bulletPoint('Можно соединять несколько наборов (номера 11-20, 21-30 и т.д.)'),
        ],
      ),
    );
  }
}

/// Заголовок секции — Orientir, крупный (>= 20px)
Widget _sectionTitle(String text) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        fontFamily: 'Orientir',
        color: Colors.amber,
      ),
    ),
  );
}

/// Подзаголовок — системный шрифт, средний размер
Widget _subTitle(String text) {
  return Padding(
    padding: const EdgeInsets.only(top: 12, bottom: 8),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

/// Пункт списка — системный шрифт, читаемый размер
Widget _bulletPoint(String text) {
  return Padding(
    padding: const EdgeInsets.only(left: 16, bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('• ', style: TextStyle(fontSize: 16)),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 16),
          ),
        ),
      ],
    ),
  );
}