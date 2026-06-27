import 'package:flutter/material.dart';

import 'tokens.dart';

/// Resolves the design-system token names the API returns
/// (`color: "--cat-food"`, `icon: "restaurant"`) into Flutter [Color]s and
/// [IconData]. The readme confirms the app ships Flutter's Material Icons, so
/// we map ligature names to the built-in `Icons.*` set.
class CategoryStyle {
  CategoryStyle._();

  static const Map<String, Color> _colors = {
    '--cat-food': AppColors.catFood,
    '--cat-utility': AppColors.catUtility,
    '--cat-shisha': AppColors.catShisha,
    '--cat-entertainment': AppColors.catEntertainment,
    '--cat-travel': AppColors.catTravel,
    '--cat-misc': AppColors.catMisc,
    '--cat-groceries': AppColors.catGroceries,
    '--cat-health': AppColors.catHealth,
    '--cat-shopping': AppColors.catShopping,
    '--cat-subscriptions': AppColors.catSubscriptions,
    // Brand fallbacks sometimes used for chips.
    '--brand-500': AppColors.brand500,
  };

  static const Map<String, IconData> _icons = {
    'restaurant': Icons.restaurant,
    'bolt': Icons.bolt,
    'cloud': Icons.cloud,
    'confirmation_number': Icons.confirmation_number,
    'flight': Icons.flight,
    'shopping_basket': Icons.shopping_basket,
    'favorite': Icons.favorite,
    'shopping_bag': Icons.shopping_bag,
    'subscriptions': Icons.subscriptions,
    'category': Icons.category,
    'fitness_center': Icons.fitness_center,
    'savings': Icons.savings,
    'payments': Icons.payments,
  };

  static Color color(String token) => _colors[token] ?? AppColors.catMisc;

  static IconData icon(String ligature) => _icons[ligature] ?? Icons.category;
}
