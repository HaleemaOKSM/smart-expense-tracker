import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../models/expense.dart';
import '../utils/theme.dart';
import '../utils/formatters.dart';

class ExpenseCard extends StatelessWidget {
  final Expense expense;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const ExpenseCard({
    super.key,
    required this.expense,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: Slidable(
        // Swipe action to quickly remove an expense
        endActionPane: ActionPane(
          motion: const DrawerMotion(),
          extentRatio: 0.25,
          children: [
            SlidableAction(
              onPressed: (_) => onDelete(),
              backgroundColor: AppTheme.error,
              foregroundColor: AppTheme.accent,
              icon: Icons.delete_rounded,
              borderRadius: BorderRadius.circular(14),
            ),
          ],
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          // Main expense card container
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.cardBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.divider),
            ),
            child: Row(
              children: [
                // Small colored icon showing the expense category
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: expense.category.color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    expense.category.icon,
                    color: expense.category.color,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),

                // Expense title + extra details underneath
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Expense title with ellipsis if too long
                      Text(
                        expense.title,
                        style: const TextStyle(
                          color: AppTheme.accent,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          // Category label with background color matching the category color
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: expense.category.color.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              expense.category.label,
                              style: TextStyle(
                                color: expense.category.color,
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),

                          // Relative date of the expense
                          Text(
                            Formatters.relativeDate(expense.date),
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Amount section displayed on the right
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Expense amount formatted as currency, shown in red to indicate it's an expense
                    Text(
                      '- ${Formatters.currency(expense.amount)}',
                      style: const TextStyle(
                        color: AppTheme.error,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (expense.note != null && expense.note!.isNotEmpty)
                      const Icon(
                        Icons.note_rounded,
                        color: AppTheme.textSecondary,
                        size: 14,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
