import 'package:flutter/widgets.dart';

import '../../core/theme/category_palette.dart';

class Category {
  final int id;
  final String name;
  final String iconName; // ligature, e.g. "restaurant"
  final String colorToken; // e.g. "--cat-food"
  final bool isDefault;

  const Category({
    required this.id,
    required this.name,
    required this.iconName,
    required this.colorToken,
    required this.isDefault,
  });

  factory Category.fromJson(Map<String, dynamic> json) => Category(
        id: json['id'] as int,
        name: json['name'] as String,
        iconName: json['icon'] as String? ?? 'category',
        colorToken: json['color'] as String? ?? '--cat-misc',
        isDefault: json['is_default'] as bool? ?? false,
      );

  Color get color => CategoryStyle.color(colorToken);
  IconData get icon => CategoryStyle.icon(iconName);
}
