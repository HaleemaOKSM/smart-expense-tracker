import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/expense.dart';

// Database service responsible for managing all SQLite database operations
// Uses the Singleton pattern to ensure only one database instance exists
class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();

  factory DatabaseService() => _instance;

  DatabaseService._internal();

  Database? _database;

  // Returns the database instance.
  // If it does not exist yet, it is created and initialized.
  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDatabase();

    // Inserts sample data for testing when the database is empty
    await insertTestData();

    return _database!;
  }

  // Creates and configures the local SQLite database
  // Also creates the required tables on first launch
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'expenses.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        // Stores all expense records
        await db.execute('''
          CREATE TABLE expenses(
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            amount REAL NOT NULL,
            category TEXT NOT NULL,
            date INTEGER NOT NULL,
            note TEXT
          )
        ''');

        // Stores budget limits for each category
        await db.execute('''
          CREATE TABLE budgets(
            category TEXT PRIMARY KEY,
            limit_amount REAL NOT NULL
          )
        ''');
      },
    );
  }

  // Inserts sample expenses for testing charts and statistics
  // Data is only inserted if the database is empty
  Future<void> insertTestData() async {
    final db = await database;

    final existing = await db.query('expenses', limit: 1);

    if (existing.isNotEmpty) return;

  final now = DateTime.now();

final testExpenses = [
  // Previous month
  {
    'id': '5',
    'title': 'Essence',
    'amount': 500.0,
    'category': 'transport',
    'date': DateTime(now.year, now.month - 1, 3).millisecondsSinceEpoch,
    'note': '',
  },
  {
    'id': '6',
    'title': 'Internet',
    'amount': 249.0,
    'category': 'bills',
    'date': DateTime(now.year, now.month - 1, 12).millisecondsSinceEpoch,
    'note': '',
  },
  {
    'id': '7',
    'title': 'Pharmacie',
    'amount': 120.0,
    'category': 'health',
    'date': DateTime(now.year, now.month - 1, 20).millisecondsSinceEpoch,
    'note': '',
  },

  // Two months ago
  {
    'id': '8',
    'title': 'Électricité',
    'amount': 320.0,
    'category': 'bills',
    'date': DateTime(now.year, now.month - 2, 5).millisecondsSinceEpoch,
    'note': '',
  },
  {
    'id': '9',
    'title': 'Vêtements',
    'amount': 650.0,
    'category': 'shopping',
    'date': DateTime(now.year, now.month - 2, 16).millisecondsSinceEpoch,
    'note': '',
  },
  {
    'id': '10',
    'title': 'Café',
    'amount': 35.0,
    'category': 'food',
    'date': DateTime(now.year, now.month - 2, 25).millisecondsSinceEpoch,
    'note': '',
  },

  // Three months ago
  {
    'id': '11',
    'title': 'Voyage',
    'amount': 1200.0,
    'category': 'entertainment',
    'date': DateTime(now.year, now.month - 3, 10).millisecondsSinceEpoch,
    'note': '',
  },
  {
    'id': '12',
    'title': 'Courses',
    'amount': 390.0,
    'category': 'food',
    'date': DateTime(now.year, now.month - 3, 22).millisecondsSinceEpoch,
    'note': '',
  },
];
    for (final expense in testExpenses) {
      await db.insert(
        'expenses',
        expense,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  // ==========================
  // Expense CRUD Operations
  // ==========================

  // Inserts a new expense into the database
  Future<void> insertExpense(Expense expense) async {
    final db = await database;

    await db.insert(
      'expenses',
      expense.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Retrieves all expenses ordered from newest to oldest
  Future<List<Expense>> getAllExpenses() async {
    final db = await database;

    final maps = await db.query(
      'expenses',
      orderBy: 'date DESC',
    );

    return maps.map((m) => Expense.fromMap(m)).toList();
  }

  // Retrieves expenses belonging to a specific month and year
  Future<List<Expense>> getExpensesByMonth(
    int year,
    int month,
  ) async {
    final db = await database;

    final start =
        DateTime(year, month, 1).millisecondsSinceEpoch;

    final end = DateTime(
      year,
      month + 1,
      0,
      23,
      59,
      59,
    ).millisecondsSinceEpoch;

    final maps = await db.query(
      'expenses',
      where: 'date >= ? AND date <= ?',
      whereArgs: [start, end],
      orderBy: 'date DESC',
    );

    return maps.map((m) => Expense.fromMap(m)).toList();
  }

  // Updates an existing expense
  Future<void> updateExpense(Expense expense) async {
    final db = await database;

    await db.update(
      'expenses',
      expense.toMap(),
      where: 'id = ?',
      whereArgs: [expense.id],
    );
  }

  // Deletes an expense by its identifier
  Future<void> deleteExpense(String id) async {
    final db = await database;

    await db.delete(
      'expenses',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ==========================
  // Budget Operations
  // ==========================

  // Creates or updates a budget limit for a category
  Future<void> setBudget(
    ExpenseCategory category,
    double limit,
  ) async {
    final db = await database;

    await db.insert(
      'budgets',
      {
        'category': category.name,
        'limit_amount': limit,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Retrieves all category budgets
  Future<Map<ExpenseCategory, double>> getAllBudgets() async {
    final db = await database;

    final maps = await db.query('budgets');

    final result = <ExpenseCategory, double>{};

    for (final map in maps) {
      final category = ExpenseCategory.values.firstWhere(
        (e) => e.name == map['category'],
        orElse: () => ExpenseCategory.other,
      );

      result[category] =
          (map['limit_amount'] as num).toDouble();
    }

    return result;
  }
}
