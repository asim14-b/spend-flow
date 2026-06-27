import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../data/models/dashboard.dart';
import 'amount_text.dart';

/// Monthly budget / threshold progress bar. Colors shift brand → warning → danger.
class BudgetProgress extends StatelessWidget {
  final BudgetStatus budget;
  final bool showLabels;

  const BudgetProgress({super.key, required this.budget, this.showLabels = true});

  @override
  Widget build(BuildContext context) {
    final pct = budget.percentUsed;
    final clamped = (pct.clamp(0, 100)) / 100.0;

    final (Gradient fill, Color labelColor) = switch (budget.state) {
      BudgetState.over => (
          const LinearGradient(colors: [Color(0xFFDC2626), Color(0xFFB91C1C)]),
          AppColors.danger
        ),
      BudgetState.caution => (
          const LinearGradient(colors: [Color(0xFFF59E0B), Color(0xFFF97316)]),
          AppColors.warning
        ),
      _ => (AppColors.brandGradient, AppColors.textMuted),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showLabels) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                budget.state == BudgetState.over
                    ? 'Over budget'
                    : '$pct% of budget used',
                style: TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600, color: labelColor),
              ),
              if (budget.threshold != null)
                Row(
                  children: [
                    AmountText(budget.spent,
                        size: 13,
                        weight: FontWeight.w700,
                        tone: budget.state == BudgetState.over
                            ? AmountTone.danger
                            : AmountTone.normal),
                    const Text(' / ',
                        style: TextStyle(fontSize: 13, color: AppColors.textMuted)),
                    AmountText(budget.threshold!,
                        size: 13, weight: FontWeight.w600, tone: AmountTone.muted),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadii.pill),
          child: Stack(
            children: [
              Container(height: 12, color: AppColors.slate200),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: clamped),
                duration: const Duration(milliseconds: 500),
                curve: const Cubic(0.4, 0, 0.2, 1),
                builder: (context, v, _) => FractionallySizedBox(
                  widthFactor: v,
                  child: Container(
                    height: 12,
                    decoration: BoxDecoration(
                      gradient: fill,
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
