import 'package:flutter/material.dart';

import 'game/game_page.dart';

void main() => runApp(const JuegoApp());

class JuegoApp extends StatelessWidget {
  const JuegoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Acomoda los objetos',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const GamePage(),
    );
  }
}
