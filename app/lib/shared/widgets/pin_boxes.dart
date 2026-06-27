import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';

/// 6-box PIN display. Highlights the active box; controlled by [value].
class PinBoxes extends StatelessWidget {
  final String value;
  final int length;
  final bool masked;
  final bool error;

  const PinBoxes({
    super.key,
    required this.value,
    this.length = 6,
    this.masked = false,
    this.error = false,
  });

  @override
  Widget build(BuildContext context) {
    final active = value.length;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(length, (i) {
        final filled = i < value.length;
        final isActive = i == active;
        final borderColor = error
            ? AppColors.danger
            : isActive
                ? AppColors.accent
                : filled
                    ? AppColors.brand200
                    : AppColors.borderSubtle;
        return Container(
          width: 46,
          height: 56,
          margin: EdgeInsets.only(right: i == length - 1 ? 0 : 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: filled ? AppColors.brand50 : AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(AppRadii.md),
            border: Border.all(color: borderColor, width: 2),
            boxShadow: isActive
                ? const [BoxShadow(color: AppColors.focusRing, blurRadius: 0, spreadRadius: 4)]
                : null,
          ),
          child: Text(
            filled ? (masked ? '•' : value[i]) : '',
            style: AppTheme.amount(size: 24, weight: FontWeight.w700),
          ),
        );
      }),
    );
  }
}

/// Numeric keypad for PIN / amount entry. `onKey` receives a digit, or 'del'.
class NumericKeypad extends StatelessWidget {
  final void Function(String key) onKey;
  final bool showDecimal;

  const NumericKeypad({super.key, required this.onKey, this.showDecimal = false});

  @override
  Widget build(BuildContext context) {
    final keys = [
      '1', '2', '3',
      '4', '5', '6',
      '7', '8', '9',
      showDecimal ? '.' : '', '0', 'del',
    ];
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.9,
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      children: keys.map((k) {
        if (k.isEmpty) return const SizedBox.shrink();
        return Material(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(AppRadii.md),
          elevation: 0,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadii.md),
            onTap: () => onKey(k),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadii.md),
                boxShadow: const [
                  BoxShadow(color: Color(0x0F0F172A), blurRadius: 2, offset: Offset(0, 1)),
                ],
              ),
              alignment: Alignment.center,
              child: k == 'del'
                  ? const Icon(Icons.backspace_outlined,
                      size: 22, color: AppColors.textMuted)
                  : Text(k,
                      style: AppTheme.amount(size: 22, weight: FontWeight.w600)),
            ),
          ),
        );
      }).toList(),
    );
  }
}
