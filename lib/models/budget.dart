import 'expense.dart';

// Budget model to track spending limits for each category
class Budget {
  final ExpenseCategory category;
  final double limit;
  final double spent;

  Budget({
    required this.category,
    required this.limit,
    required this.spent,
  });

  double get remaining => limit - spent;
  double get percentage => spent / limit;
  bool get isOverBudget => spent > limit;

  //converts budget into database format
  Map<String, dynamic> toMap() {
    return {
      'category': category.name,
      'limit': limit,
      'spent': spent,
    };
  }

  //converts database format into budget object
  factory Budget.fromMap(Map<String, dynamic> map) {
    return Budget(
      category: ExpenseCategory.values.firstWhere(
        (e) => e.name == map['category'],
        orElse: () => ExpenseCategory.other,
      ),
      limit: (map['limit'] as num).toDouble(),
      spent: 0,
    );
  }
}
