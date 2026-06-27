import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../core/utils/date_format.dart';
import '../../data/models/expense.dart';
import 'amount_text.dart';
import 'category_avatar.dart';

/// A single expense line — the workhorse row of the dashboard and history.
class ExpenseRow extends StatelessWidget {
  final Expense expense;
  final VoidCallback? onTap;

  const ExpenseRow({super.key, required this.expense, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        child: Row(
          children: [
            CategoryAvatar(
              icon: expense.category.icon,
              color: expense.category.color,
              size: 44,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    expense.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textStrong),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${expense.category.name} · ${Dates.relative(expense.spentAt)}',
                    style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            AmountText(
              -expense.amount.abs(),
              size: 16,
              weight: FontWeight.w600,
            ),
          ],
        ),
      ),
    );
  }
}
