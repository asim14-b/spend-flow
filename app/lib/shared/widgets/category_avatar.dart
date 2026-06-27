import 'package:flutter/material.dart';

/// Round category avatar — a soft-tinted disc with the category's icon.
class CategoryAvatar extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  final bool filled;

  const CategoryAvatar({
    super.key,
    required this.icon,
    required this.color,
    this.size = 44,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        // 16% tint of the category color on white, matching color-mix() in the DS.
        color: filled ? color : Color.alphaBlend(color.withOpacity(0.16), Colors.white),
      ),
      child: Icon(
        icon,
        size: size * 0.5,
        color: filled ? Colors.white : color,
      ),
    );
  }
}
