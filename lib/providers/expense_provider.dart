import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/expense.dart';
import '../models/budget.dart';
import '../services/database_service.dart';

class ExpenseProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();
  final _uuid = const Uuid();

  List<Expense> _expenses = [];
  Map<ExpenseCategory, double> _budgets = {};
  bool _isLoading = false;
  int _selectedYear = DateTime.now().year;
  int _selectedMonth = DateTime.now().month;

  List<Expense> get expenses => _expenses;
  Map<ExpenseCategory, double> get budgets => _budgets;
  bool get isLoading => _isLoading;
  int get selectedYear => _selectedYear;
  int get selectedMonth => _selectedMonth;

  double get totalThisMonth =>
      _expenses.fold(0, (sum, e) => sum + e.amount);

  double get totalToday {
    final today = DateTime.now();
    return _expenses
        .where((e) =>
            e.date.year == today.year &&
            e.date.month == today.month &&
            e.date.day == today.day)
        .fold(0, (sum, e) => sum + e.amount);
  }

  Map<ExpenseCategory, double> get categoryTotals {
    final totals = <ExpenseCategory, double>{};
    for (final expense in _expenses) {
      totals[expense.category] =
          (totals[expense.category] ?? 0) + expense.amount;
    }
    // Sort by amount descending
    final sorted = Map.fromEntries(
      totals.entries.toList()..sort((a, b) => b.value.compareTo(a.value)),
    );
    return sorted;
  }

  List<Budget> get budgetStatus {
    return _budgets.entries.map((entry) {
      final spent = categoryTotals[entry.key] ?? 0;
      return Budget(
        category: entry.key,
        limit: entry.value,
        spent: spent,
      );
    }).toList();
  }

  // Daily expenses for the current month (for line chart)
  Map<int, double> get dailyExpenses {
    final daily = <int, double>{};
    for (final expense in _expenses) {
      final day = expense.date.day;
      daily[day] = (daily[day] ?? 0) + expense.amount;
    }
    return daily;
  }

  // Weekly totals (last 7 days)
  List<double> get weeklyTotals {
    final result = List.filled(7, 0.0);
    final today = DateTime.now();
    for (int i = 0; i < 7; i++) {
      final day = today.subtract(Duration(days: 6 - i));
      result[i] = _expenses
          .where((e) =>
              e.date.year == day.year &&
              e.date.month == day.month &&
              e.date.day == day.day)
          .fold(0, (sum, e) => sum + e.amount);
    }
    return result;
  }

  List<Expense> get recentExpenses => _expenses.take(5).toList();

  Future<void> loadExpenses() async {
    _isLoading = true;
    notifyListeners();

    try {
      _expenses = await _db.getExpensesByMonth(_selectedYear, _selectedMonth);
      _budgets = await _db.getAllBudgets();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> changeMonth(int year, int month) async {
    _selectedYear = year;
    _selectedMonth = month;
    await loadExpenses();
  }

  Future<void> addExpense({
    required String title,
    required double amount,
    required ExpenseCategory category,
    required DateTime date,
    String? note,
  }) async {
    final expense = Expense(
      id: _uuid.v4(),
      title: title,
      amount: amount,
      category: category,
      date: date,
      note: note,
    );
    await _db.insertExpense(expense);
    await loadExpenses();
  }

  Future<void> updateExpense(Expense expense) async {
    await _db.updateExpense(expense);
    await loadExpenses();
  }

  Future<void> deleteExpense(String id) async {
    await _db.deleteExpense(id);
    await loadExpenses();
  }

  Future<void> setBudget(ExpenseCategory category, double limit) async {
    await _db.setBudget(category, limit);
    _budgets[category] = limit;
    notifyListeners();
  }

  Future<List<Expense>> getAllExpenses() async {
    return await _db.getAllExpenses();
  }
}
