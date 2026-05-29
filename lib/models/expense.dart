import 'package:flutter/material.dart';

// expense categories
enum ExpenseCategory {
  food,
  transport,
  shopping,
  health,
  entertainment,
  housing,
  education,
  travel,
  other,
}


extension ExpenseCategoryExtension on ExpenseCategory {
  String get label {
    switch (this) {
      case ExpenseCategory.food:
        return 'Alimentation';
      case ExpenseCategory.transport:
        return 'Transport';
      case ExpenseCategory.shopping:
        return 'Shopping';
      case ExpenseCategory.health:
        return 'Santé';
      case ExpenseCategory.entertainment:
        return 'Loisirs';
      case ExpenseCategory.housing:
        return 'Logement';
      case ExpenseCategory.education:
        return 'Éducation';
      case ExpenseCategory.travel:
        return 'Voyage';
      case ExpenseCategory.other:
        return 'Autre';
    }
  }

  IconData get icon {
    switch (this) {
      case ExpenseCategory.food:
        return Icons.restaurant_rounded;
      case ExpenseCategory.transport:
        return Icons.directions_car_rounded;
      case ExpenseCategory.shopping:
        return Icons.shopping_bag_rounded;
      case ExpenseCategory.health:
        return Icons.favorite_rounded;
      case ExpenseCategory.entertainment:
        return Icons.movie_rounded;
      case ExpenseCategory.housing:
        return Icons.home_rounded;
      case ExpenseCategory.education:
        return Icons.school_rounded;
      case ExpenseCategory.travel:
        return Icons.flight_rounded;
      case ExpenseCategory.other:
        return Icons.category_rounded;
    }
  }

  Color get color {
    switch (this) {
      case ExpenseCategory.food:
        return const Color(0xFFFF6B6B);
      case ExpenseCategory.transport:
        return const Color.fromARGB(255, 23, 195, 183);
      case ExpenseCategory.shopping:
        return const Color(0xFFFFE66D);
      case ExpenseCategory.health:
        return const Color.fromARGB(255, 238, 101, 113);
      case ExpenseCategory.entertainment:
        return const Color.fromARGB(255, 2, 220, 140);
      case ExpenseCategory.housing:
        return const Color(0xFF6C63FF);
      case ExpenseCategory.education:
        return const Color(0xFFFFB347);
      case ExpenseCategory.travel:
        return const Color.fromARGB(255, 38, 77, 93);
      case ExpenseCategory.other:
        return const Color.fromARGB(255, 61, 177, 236);
    }
  }

  String get name => toString().split('.').last;
}

// expense model to represent each expense entry in the app
class Expense {
  final String id;
  final String title;
  final double amount;
  final ExpenseCategory category;
  final DateTime date;
  final String? note;

  Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    this.note,
  });

  //converts expense into database format
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'category': category.name,
      'date': date.millisecondsSinceEpoch,
      'note': note,
    };
  }

  //converts database format into expense object
  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'],
      title: map['title'],
      amount: (map['amount'] as num).toDouble(),
      category: ExpenseCategory.values.firstWhere(
        (e) => e.name == map['category'],
        orElse: () => ExpenseCategory.other,
      ),
      date: DateTime.fromMillisecondsSinceEpoch(map['date']),
      note: map['note'],
    );
  }

  // creates a copy of the expense with updated fields
  Expense copyWith({
    String? id,
    String? title,
    double? amount,
    ExpenseCategory? category,
    DateTime? date,
    String? note,
  }) {
    return Expense(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
      note: note ?? this.note,
    );
  }
}
