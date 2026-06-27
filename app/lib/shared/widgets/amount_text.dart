import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/money.dart';

enum AmountTone { normal, muted, onBrand, success, danger }

/// Formatted money amount: Poppins tabular numerals with the small dimmed `Rs`
/// prefix, exactly like the design system's AmountText.
class AmountText extends StatelessWidget {
  final double value;
  final double size;
  final FontWeight weight;
  final AmountTone tone;
  final String currency;
  final bool showSign;

  const AmountText(
    this.value, {
    super.key,
    this.size = 20,
    this.weight = FontWeight.w700,
    this.tone = AmountTone.normal,
    this.currency = 'Rs',
    this.showSign = false,
  });

  Color get _color => switch (tone) {
        AmountTone.normal => AppColors.textStrong,
        AmountTone.muted => AppColors.textMuted,
        AmountTone.onBrand => Colors.white,
        AmountTone.success => AppColors.success,
        AmountTone.danger => AppColors.danger,
      };

  @override
  Widget build(BuildContext context) {
    final base = AppTheme.amount(size: size, weight: weight, color: _color);
    final sign = showSign ? (value < 0 ? '−' : '+') : (value < 0 ? '−' : '');
    final grouped = Money.number(value);

    return RichText(
      text: TextSpan(
        style: base,
        children: [
          TextSpan(text: sign),
          TextSpan(
            text: '$currency ',
            style: base.copyWith(
              fontSize: size * 0.66,
              fontWeight: FontWeight.w600,
              color: _color.withOpacity(0.7),
            ),
          ),
          TextSpan(text: grouped),
        ],
      ),
    );
  }
}
