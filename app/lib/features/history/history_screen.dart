import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/tokens.dart';
import '../../core/utils/money.dart';
import '../../data/models/dashboard.dart';
import '../../shared/widgets/amount_text.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_input.dart';
import '../../shared/widgets/category_chip.dart';
import '../../shared/widgets/expense_row.dart';
import '../../state/dashboard_controller.dart';
import '../../state/history_controller.dart';
import '../../state/providers.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _delete(int id) async {
    try {
      await ref.read(expenseRepositoryProvider).delete(id);
      ref.read(historyControllerProvider.notifier).refresh();
      ref.read(dashboardControllerProvider.notifier).refresh();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not delete that expense.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(historyControllerProvider);
    final controller = ref.read(historyControllerProvider.notifier);
    final cats = ref.watch(categoriesProvider);

    return RefreshIndicator(
      color: AppColors.brand500,
      onRefresh: controller.refresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 8, bottom: 16),
            child: Text('History',
                style: TextStyle(
                    fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.textStrong)),
          ),
          if (state.trend != null && state.trend!.points.isNotEmpty)
            _TrendCard(trend: state.trend!),
          const SizedBox(height: 16),
          AppInput(
            controller: _search,
            leadingIcon: Icons.search,
            hintText: 'Search expenses',
            onChanged: controller.setQuery,
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 40,
            child: cats.maybeWhen(
              data: (list) => ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  CategoryChip(
                    label: 'All',
                    selected: state.categoryFilterId == null,
                    onTap: () => controller.setCategoryFilter(null),
                  ),
                  const SizedBox(width: 8),
                  ...list.expand((c) => [
                        CategoryChip(
                          label: c.name,
                          icon: c.icon,
                          color: c.color,
                          selected: state.categoryFilterId == c.id,
                          onTap: () => controller.setCategoryFilter(c.id),
                        ),
                        const SizedBox(width: 8),
                      ]),
                ],
              ),
              orElse: () => const SizedBox.shrink(),
            ),
          ),
          const SizedBox(height: 16),
          state.results.when(
            loading: () => const Padding(
              padding: EdgeInsets.only(top: 40),
              child: Center(child: CircularProgressIndicator(color: AppColors.brand500)),
            ),
            error: (e, _) => Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Center(
                  child: Text(e.toString(),
                      style: const TextStyle(color: AppColors.textMuted))),
            ),
            data: (items) {
              if (items.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.only(top: 48),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.receipt_long, size: 40, color: AppColors.textFaint),
                        SizedBox(height: 12),
                        Text('No expenses match your filters.',
                            style: TextStyle(color: AppColors.textMuted)),
                      ],
                    ),
                  ),
                );
              }
              final total = items.fold<double>(0, (s, e) => s + e.amount);
              return AppCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${items.length} expense${items.length == 1 ? '' : 's'}',
                              style: const TextStyle(
                                  fontSize: 13, color: AppColors.textMuted)),
                          AmountText(total,
                              size: 14, weight: FontWeight.w700, tone: AmountTone.muted),
                        ],
                      ),
                    ),
                    ...List.generate(items.length, (i) {
                      final e = items[i];
                      return Dismissible(
                        key: ValueKey(e.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 16),
                          decoration: BoxDecoration(
                            color: AppColors.dangerSoft,
                            borderRadius: BorderRadius.circular(AppRadii.md),
                          ),
                          child: const Icon(Icons.delete_outline, color: AppColors.danger),
                        ),
                        confirmDismiss: (_) async => await _confirmDelete(context, e.name),
                        onDismissed: (_) => _delete(e.id),
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border(
                              top: i == 0
                                  ? BorderSide.none
                                  : const BorderSide(color: AppColors.slate100),
                            ),
                          ),
                          child: ExpenseRow(expense: e),
                        ),
                      );
                    }),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<bool> _confirmDelete(BuildContext context, String name) async {
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Delete expense?'),
            content: Text('"$name" will be permanently removed.'),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Delete', style: TextStyle(color: AppColors.danger)),
              ),
            ],
          ),
        ) ??
        false;
  }
}

class _TrendCard extends StatelessWidget {
  final MonthlyTrend trend;
  const _TrendCard({required this.trend});

  @override
  Widget build(BuildContext context) {
    final points = trend.points;
    final maxY = points.fold<double>(0, (m, p) => p.total > m ? p.total : m);
    final safeMax = maxY <= 0 ? 1.0 : maxY * 1.25;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Monthly trend',
                  style: TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.textStrong)),
              if (trend.changePct != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: trend.changePct! > 0 ? AppColors.dangerSoft : AppColors.successSoft,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                  child: Text(
                    '${trend.changePct! > 0 ? '↑' : '↓'} ${trend.changePct!.abs()}%',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: trend.changePct! > 0 ? AppColors.danger : AppColors.success,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 150,
            child: BarChart(
              BarChartData(
                maxY: safeMax,
                alignment: BarChartAlignment.spaceAround,
                borderData: FlBorderData(show: false),
                gridData: const FlGridData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 24,
                      getTitlesWidget: (value, _) {
                        final i = value.toInt();
                        if (i < 0 || i >= points.length) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(points[i].month,
                              style: const TextStyle(
                                  fontSize: 11, color: AppColors.textMuted)),
                        );
                      },
                    ),
                  ),
                ),
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => AppColors.slate900,
                    getTooltipItem: (group, _, rod, __) => BarTooltipItem(
                      Money.label(points[group.x].total),
                      const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                barGroups: List.generate(points.length, (i) {
                  final isLast = i == points.length - 1;
                  return BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: points[i].total,
                        width: 18,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                        gradient: isLast ? AppColors.brandGradient : null,
                        color: isLast ? null : AppColors.slate200,
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
