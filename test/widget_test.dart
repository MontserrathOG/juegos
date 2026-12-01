import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:juegos/game/game_state.dart';
import 'package:juegos/game/widgets.dart';
import 'package:juegos/main.dart';

void main() {
  test('colocar en la caja correcta suma; en la incorrecta cuenta error', () {
    final game = GameState(levelIndex: 0, random: Random(1));
    expect(game.tray.length, game.totalItems);

    final item = game.tray.first;
    final wrong = game.categories.firstWhere((c) => c.id != item.category.id);
    expect(game.place(item, wrong), isFalse);
    expect(game.errors, 1);
    expect(game.tray, contains(item));

    expect(game.place(item, item.category), isTrue);
    expect(game.boxes[item.category.id], [item]);
    expect(game.tray, isNot(contains(item)));
  });

  test('el nivel se completa al acomodar todo', () {
    final game = GameState(levelIndex: 1, random: Random(2));
    for (final item in [...game.tray]) {
      game.place(item, item.category);
    }
    expect(game.isComplete, isTrue);
    expect(game.errors, 0);
    expect(game.score, game.totalItems * 100);
  });

  testWidgets('todas las piezas tienen el mismo tamaño', (tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const JuegoApp());

    final sizes = tester
        .widgetList(find.byType(ItemTile))
        .map((w) => tester.getSize(find.byWidget(w)))
        .toSet();
    expect(sizes.length, 1);
    expect(find.byType(ItemTile), findsWidgets);
    await tester.pumpWidget(const SizedBox());
  });
}
