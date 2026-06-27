import '../../core/utils/money.dart';
import 'expense.dart';

enum BudgetState { healthy, caution, over, noBudget }

BudgetState _budgetStateFrom(String s) => switch (s) {
      'healthy' => BudgetState.healthy,
      'caution' => BudgetState.caution,
      'over' => BudgetState.over,
      _ => BudgetState.noBudget,
    };

class BudgetStatus {
  final double? threshold;
  final double spent;
  final double? remaining;
  final int percentUsed;
  final BudgetState state;

  const BudgetStatus({
    required this.threshold,
    required this.spent,
    required this.remaining,
    required this.percentUsed,
    required this.state,
  });

  factory BudgetStatus.fromJson(Map<String, dynamic> json) => BudgetStatus(
        threshold: json['threshold'] == null ? null : Money.parse(json['threshold']),
        spent: Money.parse(json['spent']),
        remaining: json['remaining'] == null ? null : Money.parse(json['remaining']),
        percentUsed: json['percent_used'] as int? ?? 0,
        state: _budgetStateFrom(json['state'] as String? ?? 'no_budget'),
      );

  bool get hasBudget => state != BudgetState.noBudget;
}

class CategorySlice {
  final int categoryId;
  final String label;
  final String iconName;
  final String colorToken;
  final double value;

  const CategorySlice({
    required this.categoryId,
    required this.label,
    required this.iconName,
    required this.colorToken,
    required this.value,
  });

  factory CategorySlice.fromJson(Map<String, dynamic> json) => CategorySlice(
        categoryId: json['category_id'] as int,
        label: json['label'] as String,
        iconName: json['icon'] as String? ?? 'category',
        colorToken: json['color'] as String? ?? '--cat-misc',
        value: Money.parse(json['value']),
      );
}

class Dashboard {
  final String monthLabel;
  final double total;
  final BudgetStatus budget;
  final List<CategorySlice> byCategory;
  final List<Expense> recent;

  const Dashboard({
    required this.monthLabel,
    required this.total,
    required this.budget,
    required this.byCategory,
    required this.recent,
  });

  factory Dashboard.fromJson(Map<String, dynamic> json) => Dashboard(
        monthLabel: json['month_label'] as String,
        total: Money.parse(json['total']),
        budget: BudgetStatus.fromJson(json['budget'] as Map<String, dynamic>),
        byCategory: (json['by_category'] as List)
            .map((e) => CategorySlice.fromJson(e as Map<String, dynamic>))
            .toList(),
        recent: (json['recent'] as List)
            .map((e) => Expense.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class MonthlyPoint {
  final String month;
  final int year;
  final double total;

  const MonthlyPoint({required this.month, required this.year, required this.total});

  factory MonthlyPoint.fromJson(Map<String, dynamic> json) => MonthlyPoint(
        month: json['month'] as String,
        year: json['year'] as int,
        total: Money.parse(json['total']),
      );
}

class MonthlyTrend {
  final List<MonthlyPoint> points;
  final int? changePct;

  const MonthlyTrend({required this.points, required this.changePct});

  factory MonthlyTrend.fromJson(Map<String, dynamic> json) => MonthlyTrend(
        points: (json['points'] as List)
            .map((e) => MonthlyPoint.fromJson(e as Map<String, dynamic>))
            .toList(),
        changePct: json['change_pct'] as int?,
      );
}
