import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

enum CardTone { plain, sunken, brand }

/// Base surface card — white, 24px radius, soft shadow. `CardTone.brand` swaps
/// in the gradient and a violet glow for the hero panel.
class AppCard extends StatelessWidget {
  final Widget child;
  final CardTone tone;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  const AppCard({
    super.key,
    required this.child,
    this.tone = CardTone.plain,
    this.padding = const EdgeInsets.all(AppSpacing.s5),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final BoxDecoration decoration = switch (tone) {
      CardTone.plain => BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(AppRadii.xl),
          border: Border.all(color: AppColors.slate100),
          boxShadow: AppShadows.sm,
        ),
      CardTone.sunken => BoxDecoration(
          color: AppColors.surfaceSunken,
          borderRadius: BorderRadius.circular(AppRadii.xl),
          border: Border.all(color: AppColors.slate200),
        ),
      CardTone.brand => BoxDecoration(
          gradient: AppColors.brandGradient,
          borderRadius: BorderRadius.circular(AppRadii.xl),
          boxShadow: AppShadows.brand,
        ),
    };

    final card = Container(
      padding: padding,
      decoration: decoration,
      child: child,
    );

    if (onTap == null) return card;
    return GestureDetector(onTap: onTap, child: card);
  }
}
