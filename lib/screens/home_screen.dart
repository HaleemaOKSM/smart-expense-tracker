import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/expense_provider.dart';
import '../models/expense.dart';
import '../utils/theme.dart';
import '../utils/formatters.dart';
import '../widgets/expense_card.dart';
import '../widgets/month_selector.dart';
import 'add_expense_screen.dart';

// main dashboard screen showing expenses overview and recent transactions
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Load expenses when the screen is first displayed
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ExpenseProvider>().loadExpenses();
    });
  }

  // Build the main dashboard screen
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildAppBar(),
          SliverToBoxAdapter(child: _buildSummaryCard()),
          SliverToBoxAdapter(child: _buildQuickStats()),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Transactions récentes',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: const Text('Voir tout',
                        style: TextStyle(color: AppTheme.accent)),
                  ),
                ],
              ),
            ),
          ),
          _buildExpensesList(),
          const SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),
      // Floating action button to add a new expense
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
        ),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Ajouter'),
        backgroundColor: AppTheme.accent,
      ),
    );
  }

  // top app bar with greeting and month selector
  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 0,
      floating: true,
      backgroundColor: AppTheme.primary,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bonjour',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 14,
              fontWeight: FontWeight.normal,
            ),
          ),
          const Text(
            'Smart Expense',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      actions: [
        Consumer<ExpenseProvider>(
          builder: (context, provider, _) => MonthSelector(
            year: provider.selectedYear,
            month: provider.selectedMonth,
            onChanged: (year, month) => provider.changeMonth(year, month),
          ),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  // monthly and daily expense summary card 
  Widget _buildSummaryCard() {
    return Consumer<ExpenseProvider>(
      builder: (context, provider, _) {
        return Container(
          margin: const EdgeInsets.all(20),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppTheme.accent, Color(0xFF3B37B0)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: AppTheme.accent.withOpacity(0.4),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Dépenses ${Formatters.monthName(provider.selectedMonth)} ${provider.selectedYear}',
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 8),
              Text(
                Formatters.currency(provider.totalThisMonth),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.today_rounded,
                        color: Colors.white70, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      "Aujourd'hui: ${Formatters.currency(provider.totalToday)}",
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // top spending categories for the selected month 
  Widget _buildQuickStats() {
    return Consumer<ExpenseProvider>(
      builder: (context, provider, _) {
        final topCategories = provider.categoryTotals.entries.take(3).toList();

        if (topCategories.isEmpty) {
          return const SizedBox.shrink();
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: topCategories.map((entry) {
              final pct = provider.totalThisMonth > 0
                  ? entry.value / provider.totalThisMonth
                  : 0.0;
              return Expanded(
                child: Container(
                  margin: EdgeInsets.only(
                    right: topCategories.indexOf(entry) < topCategories.length - 1 ? 8 : 0,
                  ),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.divider),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: entry.key.color.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(entry.key.icon,
                            color: entry.key.color, size: 18),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        entry.key.label,
                        style: const TextStyle(
                            color: AppTheme.textSecondary, fontSize: 11),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${(pct * 100).toInt()}%',
                        style: TextStyle(
                          color: entry.key.color,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  // list of recent expenses with loading and empty states
  Widget _buildExpensesList() {
    return Consumer<ExpenseProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const SliverToBoxAdapter(
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(40),
                child: CircularProgressIndicator(color: AppTheme.accent),
              ),
            ),
          );
        }

        if (provider.expenses.isEmpty) {
          return SliverToBoxAdapter(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: Column(
                  children: [
                    Icon(Icons.receipt_long_rounded,
                        size: 64, color: AppTheme.textSecondary.withOpacity(0.4)),
                    const SizedBox(height: 16),
                    const Text(
                      'Aucune dépense ce mois',
                      style: TextStyle(
                          color: AppTheme.textSecondary, fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Appuyez sur + pour ajouter',
                      style: TextStyle(
                          color: AppTheme.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final expense = provider.expenses[index];
              return ExpenseCard(
                expense: expense,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddExpenseScreen(expense: expense),
                  ),
                ),
                onDelete: () =>
                    provider.deleteExpense(expense.id),
              );
            },
            childCount: provider.expenses.length,
          ),
        );
      },
    );
  }
}
