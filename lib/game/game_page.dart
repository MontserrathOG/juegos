import 'dart:async';

import 'package:flutter/material.dart';

import 'game_state.dart';
import 'models.dart';
import 'widgets.dart';

class GamePage extends StatefulWidget {
  const GamePage({super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  late GameState _game;
  GameItem? _selected;
  String? _errorBoxId;
  Timer? _errorTimer;
  Timer? _clock;
  final Stopwatch _stopwatch = Stopwatch();

  @override
  void initState() {
    super.initState();
    _startLevel(0);
  }

  @override
  void dispose() {
    _errorTimer?.cancel();
    _clock?.cancel();
    super.dispose();
  }

  void _startLevel(int index) {
    _errorTimer?.cancel();
    _clock?.cancel();
    _game = GameState(levelIndex: index);
    _selected = null;
    _errorBoxId = null;
    _stopwatch
      ..reset()
      ..start();
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  void _place(GameItem item, Category cat) {
    final ok = _game.place(item, cat);
    setState(() {
      _selected = null;
      if (!ok) {
        _errorBoxId = cat.id;
        _errorTimer?.cancel();
        _errorTimer = Timer(const Duration(milliseconds: 450), () {
          if (mounted) setState(() => _errorBoxId = null);
        });
      }
    });
    if (!ok) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('${item.name} no va en ${cat.name}'),
            duration: const Duration(milliseconds: 900),
            backgroundColor: Colors.red.shade400,
          ),
        );
    }
    if (_game.isComplete) {
      _stopwatch.stop();
      _clock?.cancel();
      WidgetsBinding.instance.addPostFrameCallback((_) => _showWinDialog());
    }
  }

  String get _elapsed {
    final s = _stopwatch.elapsed.inSeconds;
    return '${(s ~/ 60).toString().padLeft(2, '0')}:'
        '${(s % 60).toString().padLeft(2, '0')}';
  }

  Future<void> _showWinDialog() async {
    final last = _game.isLastLevel;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.celebration, size: 48, color: Colors.amber),
        title: Text(last ? '¡Juego completado!' : '¡Nivel completado!'),
        content: Text(
          'Puntos: ${_game.score}\n'
          'Movimientos: ${_game.moves}\n'
          'Errores: ${_game.errors}\n'
          'Tiempo: $_elapsed',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() => _startLevel(_game.levelIndex));
            },
            child: const Text('Repetir'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() => _startLevel(last ? 0 : _game.levelIndex + 1));
            },
            child: Text(last ? 'Volver a empezar' : 'Siguiente nivel'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const columns = 3;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Acomoda los objetos'),
        actions: [
          _Stat(
            icon: Icons.layers,
            label: 'Nivel ${_game.levelIndex + 1}/${kLevels.length}',
          ),
          _Stat(icon: Icons.star, label: '${_game.score}'),
          _Stat(icon: Icons.touch_app, label: '${_game.moves}'),
          _Stat(icon: Icons.close, label: '${_game.errors}'),
          _Stat(icon: Icons.timer, label: _elapsed),
          IconButton(
            tooltip: 'Reiniciar nivel',
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() => _startLevel(_game.levelIndex)),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Column(
              children: [
                Text(
                  'Arrastra cada objeto a su caja (o haz clic en el objeto y luego en la caja).',
                  style: theme.textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: _game.placedCount / _game.totalItems,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 20,
                  runSpacing: 20,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final cat in _game.categories)
                      BoxWidget(
                        category: cat,
                        items: _game.boxes[cat.id]!,
                        capacity: _game.capacity,
                        columns: columns,
                        showError: _errorBoxId == cat.id,
                        onDrop: (item) => _place(item, cat),
                        onTap: () {
                          final sel = _selected;
                          if (sel != null) _place(sel, cat);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 32),
                _Tray(
                  children: [
                    for (final item in _game.tray)
                      DraggableItem(
                        key: ValueKey(item.id),
                        item: item,
                        selected: _selected == item,
                        onTap: () => setState(
                          () => _selected = _selected == item ? null : item,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Tray extends StatelessWidget {
  const _Tray({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: kTileSize + 64),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            'Objetos por acomodar (${children.length})',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: children,
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [Icon(icon, size: 18), const SizedBox(width: 4), Text(label)],
      ),
    );
  }
}
