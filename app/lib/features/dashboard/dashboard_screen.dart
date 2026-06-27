import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/category_palette.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/money.dart';
import '../../data/models/dashboard.dart';
import '../../shared/widgets/alert_banner.dart';
import '../../shared/widgets/amount_text.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/donut_chart.dart';
import '../../shared/widgets/expense_row.dart';
import '../../state/auth_controller.dart';
import '../../state/dashboard_controller.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(dashboardControllerProvider);
    final user = ref.watch(authControllerProvider).user;

    return RefreshIndicator(
      color: AppColors.brand500,
      onRefresh: () => ref.read(dashboardControllerProvider.notifier).refresh(),
      child: async.when(
        loading: () => const _Loading(),
        error: (e, _) => _ErrorState(
          message: e.toString(),
          onRetry: () => ref.read(dashboardControllerProvider.notifier).refresh(),
        ),
        data: (dash) => ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            _Header(name: user?.fullName.split(' ').first ?? 'there', initials: user?.initials ?? 'A'),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Column(
                children: [
                  _HeroCard(dash: dash),
                  if (dash.budget.state == BudgetState.caution) ...[
                    const SizedBox(height: 16),
                    AlertBanner(
                      tone: BannerTone.caution,
                      title: 'Almost at your limit',
                      message:
                          "You've used ${dash.budget.percentUsed}% of your ${dash.monthLabel} budget."
                          "${dash.budget.remaining != null ? ' ${Money.label(dash.budget.remaining!)} to go.' : ''}",
                    ),
                  ],
                  if (dash.budget.state == BudgetState.over) ...[
                    const SizedBox(height: 16),
                    AlertBanner(
                      tone: BannerTone.danger,
                      title: 'Over budget',
                      message: dash.budget.remaining != null
                          ? "You're ${Money.label(dash.budget.remaining!.abs())} over your ${dash.monthLabel} limit."
                          : "You're over your ${dash.monthLabel} limit.",
                    ),
                  ],
                  const SizedBox(height: 16),
                  _CategoryCard(dash: dash),
                  const SizedBox(height: 16),
                  _RecentCard(dash: dash),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String name;
  final String initials;
  const _Header({required this.name, required this.initials});

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12 ? 'Good morning,' : hour < 17 ? 'Good afternoon,' : 'Good evening,';
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(greeting,
                  style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
              Text(name,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textStrong)),
            ],
          ),
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
                gradient: AppColors.brandGradient, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Text(initials,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
          ),
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  final Dashboard dash;
  const _HeroCard({required this.dash});

  @override
  Widget build(BuildContext context) {
    final b = dash.budget;
    final pctClamped = (b.percentUsed.clamp(0, 100)) / 100.0;
    return AppCard(
      tone: CardTone.brand,
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Spent this month · ${dash.monthLabel}',
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withOpacity(0.85))),
          const SizedBox(height: 8),
          AmountText(dash.total, size: 44, tone: AmountTone.onBrand),
          const SizedBox(height: 18),
          if (b.hasBudget) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadii.pill),
              child: Stack(
                children: [
                  Container(height: 10, color: Colors.white.withOpacity(0.18)),
                  FractionallySizedBox(
                    widthFactor: pctClamped,
                    child: Container(
                      height: 10,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${b.percentUsed}% of ${Money.label(b.threshold!)}',
                    style: TextStyle(
                        fontSize: 12.5, color: Colors.white.withOpacity(0.9))),
                Text(
                    b.remaining != null && b.remaining! >= 0
                        ? '${Money.label(b.remaining!)} left'
                        : '${Money.label((b.remaining ?? 0).abs())} over',
                    style: TextStyle(
                        fontSize: 12.5, color: Colors.white.withOpacity(0.9))),
              ],
            ),
          ] else
            Text('Set a monthly budget in Settings to track your limit.',
                style: TextStyle(
                    fontSize: 12.5, color: Colors.white.withOpacity(0.85))),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final Dashboard dash;
  const _CategoryCard({required this.dash});

  @override
  Widget build(BuildContext context) {
    if (dash.byCategory.isEmpty) {
      return const AppCard(
        child: _EmptyHint(
          icon: Icons.donut_large,
          text: 'No spending yet this month. Tap + to add your first expense.',
        ),
      );
    }
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('By category',
              style: TextStyle(
                  fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.textStrong)),
          const SizedBox(height: 14),
          Row(
            children: [
              DonutChart(data: dash.byCategory, size: 150, thickness: 24),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  children: dash.byCategory.take(5).map((slice) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: CategoryStyle.color(slice.colorToken),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(slice.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 13, color: AppColors.textBody)),
                          ),
                          AmountText(slice.value,
                              size: 13, weight: FontWeight.w600, tone: AmountTone.muted),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RecentCard extends StatelessWidget {
  final Dashboard dash;
  const _RecentCard({required this.dash});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(4, 0, 4, 4),
            child: Text('Recent',
                style: TextStyle(
                    fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.textStrong)),
          ),
          if (dash.recent.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: _EmptyHint(
                  icon: Icons.receipt_long, text: 'No expenses logged yet today.'),
            )
          else
            ...List.generate(dash.recent.length, (i) {
              return Container(
                decoration: BoxDecoration(
                  border: Border(
                    top: i == 0
                        ? BorderSide.none
                        : const BorderSide(color: AppColors.slate100),
                  ),
                ),
                child: ExpenseRow(expense: dash.recent[i]),
              );
            }),
        ],
      ),
    );
  }
}

class _EmptyHint extends StatelessWidget {
  final IconData icon;
  final String text;
  const _EmptyHint({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.textFaint, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Text(text,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 14, height: 1.4)),
        ),
      ],
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();
  @override
  Widget build(BuildContext context) {
    return ListView(
      children: const [
        SizedBox(height: 240),
        Center(child: CircularProgressIndicator(color: AppColors.brand500)),
      ],
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const SizedBox(height: 200),
        const Icon(Icons.cloud_off, size: 40, color: AppColors.textFaint),
        const SizedBox(height: 12),
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textMuted)),
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: TextButton(onPressed: onRetry, child: const Text('Try again')),
        ),
      ],
    );
  }
}
