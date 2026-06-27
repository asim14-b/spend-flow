import '../../core/utils/money.dart';
import 'category.dart';

class Expense {
  final int id;
  final String name;
  final double amount;
  final DateTime spentAt;
  final String? note;
  final Category category;

  const Expense({
    required this.id,
    required this.name,
    required this.amount,
    required this.spentAt,
    required this.note,
    required this.category,
  });

  factory Expense.fromJson(Map<String, dynamic> json) => Expense(
        id: json['id'] as int,
        name: json['name'] as String,
        amount: Money.parse(json['amount']),
        spentAt: DateTime.parse(json['spent_at'] as String),
        note: json['note'] as String?,
        category: Category.fromJson(json['category'] as Map<String, dynamic>),
      );
}
