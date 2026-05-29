import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';
import '../models/expense.dart';
import '../models/budget.dart';
import '../utils/theme.dart';
import '../utils/formatters.dart';

class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Budgets')),
      body: Consumer<ExpenseProvider>(
        builder: (context, provider, _) {
          // Retrieves configured budgets and categories that still don't have a budget assigned
          final budgets = provider.budgetStatus;
          final unsetCategories = ExpenseCategory.values
              .where((c) => !provider.budgets.containsKey(c))
              .toList();

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (budgets.isNotEmpty) ...[
                // Shows a global summary of all budgets (total budget, spent amount, and warnings)
                _buildSummaryHeader(budgets),
                const SizedBox(height: 20),
                const Text(
                  'Budgets configurés',
                  style: TextStyle(
                    color: AppTheme.accent,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                // Displays all existing budgets with their progress, remaining amount, and edit option
                ...budgets.map((b) => _buildBudgetCard(context, b, provider)),
                const SizedBox(height: 20),
              ],

              if (unsetCategories.isNotEmpty) ...[
                const Text(
                  'Ajouter un budget',
                  style: TextStyle(
                    color: AppTheme.accent,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                // Displays categories that don't yet have a budget, allowing the user to add one
                ...unsetCategories.map(
                  (cat) => _buildAddBudgetTile(context, cat, provider),
                ),
              ],

              if (budgets.isEmpty && unsetCategories.isEmpty)
                const Center(
                  child: Text(
                    'Aucune catégorie disponible',
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  // Summary section showing total budget, total spent, and overall usage progress
  Widget _buildSummaryHeader(List<Budget> budgets) {
    // Calculates overall budget statistics for the summary card
    final totalBudget = budgets.fold(0.0, (s, b) => s + b.limit);
    final totalSpent = budgets.fold(0.0, (s, b) => s + b.spent);
    final overCount = budgets.where((b) => b.isOverBudget).length;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        // Progress bar color changes depending on budget status (safe, warning, exceeded)
        gradient: LinearGradient(
          colors: overCount > 0
              ? [const Color(0xFF8B0000), const Color(0xFFB22222)]
              : [AppTheme.surface, AppTheme.secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Budget total',
                      style: TextStyle(color: AppTheme.accent, fontSize: 12)),
                  Text(Formatters.currency(totalBudget),
                      style: const TextStyle(
                          color: AppTheme.accent,
                          fontSize: 22,
                          fontWeight: FontWeight.bold)),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text('Dépensé',
                      style: TextStyle(color: Color.fromARGB(255, 0, 0, 0), fontSize: 12)),
                  Text(Formatters.currency(totalSpent),
                      style: const TextStyle(
                          color: AppTheme.accent,
                          fontSize: 22,
                          fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: totalBudget > 0
                  ? (totalSpent / totalBudget).clamp(0, 1)
                  : 0,
              backgroundColor: const Color.fromARGB(255, 211, 212, 214),
              color: overCount > 0
                  ? AppTheme.error
                  : totalSpent / totalBudget > 0.8
                      ? AppTheme.warning
                      : AppTheme.success,
              minHeight: 8,
            ),
          ),
          // Displays a warning message if one or more categories exceed their budget
          if (overCount > 0) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.warning_rounded,
                    color: AppTheme.warning, size: 16),
                const SizedBox(width: 6),
                Text(
                  '$overCount catégorie(s) dépassent le budget',
                  style: const TextStyle(
                      color: AppTheme.warning, fontSize: 12),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }


  // budget card contains spending progress for one category, with color coding based on how close it is to the limit, and an edit button to adjust the budget
  Widget _buildBudgetCard(
      BuildContext context, Budget budget, ExpenseProvider provider) {
    final pct = budget.percentage.clamp(0.0, 1.0);
    final color = budget.isOverBudget
        ? AppTheme.error
        : pct > 0.8
            ? AppTheme.warning
            : AppTheme.success;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: budget.isOverBudget
                ? AppTheme.error.withOpacity(0.5)
                : AppTheme.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: budget.category.color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(budget.category.icon,
                    color: budget.category.color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      budget.category.label,
                      style: const TextStyle(
                          color: AppTheme.accent,
                          fontSize: 15,
                          fontWeight: FontWeight.w600),
                    ),
                    Text(
                      budget.isOverBudget
                          ? 'Dépassé de ${Formatters.currency(budget.spent - budget.limit)}'
                          : 'Reste ${Formatters.currency(budget.remaining)}',
                      style: TextStyle(color: color, fontSize: 12),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined,
                    color: AppTheme.textSecondary, size: 20),
                onPressed: () =>
                    _showBudgetDialog(context, budget.category, provider,
                        currentLimit: budget.limit),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                Formatters.currency(budget.spent),
                style: const TextStyle(
                    color: AppTheme.accent,
                    fontSize: 16,
                    fontWeight: FontWeight.bold),
              ),
              Text(
                '/ ${Formatters.currency(budget.limit)}',
                style: const TextStyle(
                    color: AppTheme.textSecondary, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: pct,
              backgroundColor: AppTheme.divider,
              color: color,
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${(pct * 100).toInt()}% utilisé',
            style: TextStyle(color: color, fontSize: 11),
          ),
        ],
      ),
    );
  }

  // Displays a tile for categories that don't have a budget yet, allowing the user to tap and set a new budget for that category
  Widget _buildAddBudgetTile(
      BuildContext context, ExpenseCategory cat, ExpenseProvider provider) {
    return InkWell(
      onTap: () => _showBudgetDialog(context, cat, provider),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: AppTheme.divider, style: BorderStyle.solid),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: cat.color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(cat.icon, color: cat.color, size: 18),
            ),
            const SizedBox(width: 12),
            Text(cat.label,
                style: const TextStyle(color: AppTheme.accent, fontSize: 14)),
            const Spacer(),
            const Icon(Icons.add_circle_outline_rounded,
                color: AppTheme.accent, size: 22),
          ],
        ),
      ),
    );
  }

  // Shows a dialog to set or edit the monthly budget for a specific category, with input validation and styling based on the category color
  void _showBudgetDialog(
      BuildContext context, ExpenseCategory category, ExpenseProvider provider,
      {double? currentLimit}) {
    final controller = TextEditingController(
        text: currentLimit != null ? currentLimit.toStringAsFixed(0) : '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(category.icon, color: category.color),
            const SizedBox(width: 10),
            Text(category.label,
                style: const TextStyle(color: AppTheme.accent)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Définir le budget mensuel (MAD)',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              style: const TextStyle(color: AppTheme.accent, fontSize: 24),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
              ],
              textAlign: TextAlign.center,
              decoration: InputDecoration(
                suffixText: 'MAD',
                suffixStyle: const TextStyle(color: AppTheme.textSecondary),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      BorderSide(color: category.color, width: 2),
                ),
              ),
              autofocus: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              final val = double.tryParse(controller.text);
              if (val != null && val > 0) {
                await provider.setBudget(category, val);
                if (ctx.mounted) Navigator.pop(ctx);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: category.color),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );
  }
}
