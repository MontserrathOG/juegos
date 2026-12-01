import 'package:flutter/material.dart';

/// Tamaño único para todos los objetos y huecos de las cajas.
const double kTileSize = 72;

class Category {
  const Category({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.items,
  });

  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final List<(IconData, String)> items;
}

class GameItem {
  const GameItem({
    required this.id,
    required this.icon,
    required this.name,
    required this.category,
  });

  final int id;
  final IconData icon;
  final String name;
  final Category category;
}

class LevelConfig {
  const LevelConfig({required this.categories, required this.itemsPerBox});

  final int categories;
  final int itemsPerBox;
}

const List<LevelConfig> kLevels = [
  LevelConfig(categories: 2, itemsPerBox: 3),
  LevelConfig(categories: 3, itemsPerBox: 4),
  LevelConfig(categories: 4, itemsPerBox: 5),
  LevelConfig(categories: 5, itemsPerBox: 6),
];

const List<Category> kCategories = [
  Category(
    id: 'comida',
    name: 'Comida',
    icon: Icons.restaurant,
    color: Colors.orange,
    items: [
      (Icons.local_pizza, 'Pizza'),
      (Icons.icecream, 'Helado'),
      (Icons.cake, 'Pastel'),
      (Icons.lunch_dining, 'Hamburguesa'),
      (Icons.egg, 'Huevo'),
      (Icons.local_cafe, 'Café'),
    ],
  ),
  Category(
    id: 'animales',
    name: 'Animales',
    icon: Icons.pets,
    color: Colors.green,
    items: [
      (Icons.cruelty_free, 'Conejo'),
      (Icons.flutter_dash, 'Pájaro'),
      (Icons.set_meal, 'Pez'),
      (Icons.bug_report, 'Insecto'),
      (Icons.emoji_nature, 'Abeja'),
      (Icons.catching_pokemon, 'Mascota'),
    ],
  ),
  Category(
    id: 'transporte',
    name: 'Transporte',
    icon: Icons.commute,
    color: Colors.blue,
    items: [
      (Icons.directions_car, 'Auto'),
      (Icons.flight, 'Avión'),
      (Icons.directions_boat, 'Barco'),
      (Icons.pedal_bike, 'Bicicleta'),
      (Icons.train, 'Tren'),
      (Icons.two_wheeler, 'Moto'),
    ],
  ),
  Category(
    id: 'deportes',
    name: 'Deportes',
    icon: Icons.emoji_events,
    color: Colors.purple,
    items: [
      (Icons.sports_soccer, 'Fútbol'),
      (Icons.sports_basketball, 'Básquet'),
      (Icons.sports_tennis, 'Tenis'),
      (Icons.sports_baseball, 'Béisbol'),
      (Icons.sports_volleyball, 'Voleibol'),
      (Icons.sports_football, 'Americano'),
    ],
  ),
  Category(
    id: 'clima',
    name: 'Clima',
    icon: Icons.cloud,
    color: Colors.teal,
    items: [
      (Icons.wb_sunny, 'Sol'),
      (Icons.ac_unit, 'Nieve'),
      (Icons.thunderstorm, 'Tormenta'),
      (Icons.water_drop, 'Lluvia'),
      (Icons.air, 'Viento'),
      (Icons.nights_stay, 'Noche'),
    ],
  ),
];
