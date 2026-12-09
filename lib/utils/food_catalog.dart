import 'dart:math';

/// Every food that has an SVG icon.
/// To add a new food: drop the SVG in assets/icons and add one line to
/// [kFoodCatalog]. `icon` is the part after "streamline-pixel_food-drink-".
/// `keys` are words matched against the food name saved in the database.
class FoodSpec {
  final String label;
  final String emoji;
  final String icon;
  final List<String> keys;

  const FoodSpec(this.label, this.emoji, this.icon, this.keys);

  String get asset => 'assets/icons/streamline-pixel_food-drink-$icon.svg';
}

const List<FoodSpec> kFoodCatalog = [
  FoodSpec('Chicken', '🍗', 'fried-chicken', ['chicken', 'ayam']),
  FoodSpec('Fish', '🐟', 'fish', ['fish', 'ikan']),
  FoodSpec('Burger', '🍔', 'hamburger', ['burger']),
  FoodSpec('Cake', '🍰', 'desert-cake', ['cake', 'kue']),
  FoodSpec('Donut', '🍩', 'desert-donut', ['donut', 'doughnut']),
  FoodSpec('Rice ball', '🍙', 'rice-ball', ['rice', 'onigiri', 'nasi']),
];

/// Finds the catalog entry that matches a food name from the database.
FoodSpec? foodSpecFor(String name) {
  final n = name.toLowerCase();
  for (final spec in kFoodCatalog) {
    if (spec.keys.any(n.contains)) return spec;
  }
  return null;
}

final Random _foodRandom = Random();

/// A random food reward from the catalog.
FoodSpec randomFood() => kFoodCatalog[_foodRandom.nextInt(kFoodCatalog.length)];