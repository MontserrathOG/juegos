import 'package:flutter/material.dart';

import 'models.dart';

/// Pieza cuadrada de tamaño fijo [kTileSize] que muestra un icono.
class ItemTile extends StatelessWidget {
  const ItemTile({
    super.key,
    required this.item,
    this.selected = false,
    this.elevated = false,
    this.revealColor = false,
  });

  final GameItem item;
  final bool selected;
  final bool elevated;

  /// Si es false se usa un color neutro para no delatar la caja correcta.
  final bool revealColor;

  @override
  Widget build(BuildContext context) {
    final color = revealColor ? item.category.color : Colors.blueGrey;
    return Tooltip(
      message: item.name,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: kTileSize,
        height: kTileSize,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? Colors.amber : color,
            width: selected ? 4 : 2,
          ),
          boxShadow: elevated
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: Icon(item.icon, size: kTileSize * 0.55, color: color),
      ),
    );
  }
}

/// Hueco vacío del mismo tamaño que una pieza.
class EmptySlot extends StatelessWidget {
  const EmptySlot({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: kTileSize,
      height: kTileSize,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 2),
      ),
    );
  }
}

/// Pieza de la bandeja que se puede arrastrar o seleccionar con un clic.
class DraggableItem extends StatelessWidget {
  const DraggableItem({
    super.key,
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final GameItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Draggable<GameItem>(
      data: item,
      feedback: Material(
        color: Colors.transparent,
        child: ItemTile(item: item, elevated: true),
      ),
      childWhenDragging: Opacity(opacity: 0.25, child: ItemTile(item: item)),
      child: MouseRegion(
        cursor: SystemMouseCursors.grab,
        child: GestureDetector(
          onTap: onTap,
          child: ItemTile(item: item, selected: selected),
        ),
      ),
    );
  }
}

/// Caja con [capacity] huecos del mismo tamaño que recibe piezas.
class BoxWidget extends StatelessWidget {
  const BoxWidget({
    super.key,
    required this.category,
    required this.items,
    required this.capacity,
    required this.columns,
    required this.showError,
    required this.onDrop,
    required this.onTap,
  });

  final Category category;
  final List<GameItem> items;
  final int capacity;
  final int columns;
  final bool showError;
  final ValueChanged<GameItem> onDrop;
  final VoidCallback onTap;

  static const double _gap = 8;
  static const double _padding = 12;

  static double widthFor(int columns) =>
      columns * kTileSize + (columns - 1) * _gap + _padding * 2 + 4;

  @override
  Widget build(BuildContext context) {
    final full = items.length >= capacity;
    return DragTarget<GameItem>(
      onAcceptWithDetails: (details) => onDrop(details.data),
      builder: (context, candidate, rejected) {
        final hovering = candidate.isNotEmpty;
        final borderColor = showError
            ? Colors.red
            : full
            ? Colors.green
            : hovering
            ? category.color
            : category.color.withValues(alpha: 0.5);
        return GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: widthFor(columns),
            padding: const EdgeInsets.all(_padding),
            decoration: BoxDecoration(
              color: showError
                  ? Colors.red.withValues(alpha: 0.12)
                  : hovering
                  ? category.color.withValues(alpha: 0.15)
                  : Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor, width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(category.icon, color: category.color),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        category.name,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: category.color,
                            ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    full
                        ? const Icon(Icons.check_circle, color: Colors.green)
                        : Text('${items.length}/$capacity'),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: _gap,
                  runSpacing: _gap,
                  children: [
                    for (var i = 0; i < capacity; i++)
                      i < items.length
                          ? ItemTile(item: items[i], revealColor: true)
                          : EmptySlot(color: category.color),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
