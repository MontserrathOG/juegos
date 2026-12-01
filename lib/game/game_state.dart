import 'dart:math';

import 'models.dart';

/// Lógica pura del juego (sin widgets) para poder probarla fácilmente.
class GameState {
  GameState({required this.levelIndex, Random? random})
    : _random = random ?? Random() {
    _setup();
  }

  final int levelIndex;
  final Random _random;

  late final List<Category> categories;
  late final int capacity;
  final List<GameItem> tray = [];
  final Map<String, List<GameItem>> boxes = {};
  int moves = 0;
  int errors = 0;

  LevelConfig get level => kLevels[levelIndex];
  bool get isLastLevel => levelIndex == kLevels.length - 1;
  bool get isComplete => tray.isEmpty;

  int get score => max(0, placedCount * 100 - errors * 25);
  int get placedCount => boxes.values.fold(0, (sum, b) => sum + b.length);
  int get totalItems => categories.length * capacity;

  void _setup() {
    final cats = [...kCategories]..shuffle(_random);
    categories = cats.take(level.categories).toList();
    capacity = level.itemsPerBox;

    var id = 0;
    for (final cat in categories) {
      boxes[cat.id] = [];
      final picks = [...cat.items]..shuffle(_random);
      for (final (icon, name) in picks.take(capacity)) {
        tray.add(GameItem(id: id++, icon: icon, name: name, category: cat));
      }
    }
    tray.shuffle(_random);
  }

  bool isBoxFull(Category cat) => boxes[cat.id]!.length >= capacity;

  /// Intenta colocar [item] en la caja [cat]. Devuelve true si fue correcto.
  bool place(GameItem item, Category cat) {
    if (!tray.contains(item)) return false;
    moves++;
    if (item.category.id != cat.id || isBoxFull(cat)) {
      errors++;
      return false;
    }
    tray.remove(item);
    boxes[cat.id]!.add(item);
    return true;
  }
}
