import 'package:flutter/material.dart';
import '../utils/theme.dart';
import '../utils/formatters.dart';

class MonthSelector extends StatelessWidget {
  final int year;
  final int month;
  final Function(int year, int month) onChanged;

  const MonthSelector({
    super.key,
    required this.year,
    required this.month,
    required this.onChanged,
  });

  void _previous() {
    if (month == 1) {
      onChanged(year - 1, 12);
    } else {
      onChanged(year, month - 1);
    }
  }

  void _next() {
    final now = DateTime.now();
    if (year == now.year && month == now.month) return;
    if (month == 12) {
      onChanged(year + 1, 1);
    } else {
      onChanged(year, month + 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isCurrentMonth = year == now.year && month == now.month;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left_rounded,
                color: AppTheme.accent, size: 20),
            onPressed: _previous,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
          ),
          Text(
            '${Formatters.monthName(month).substring(0, 3)} $year',
            style: const TextStyle(
              color: AppTheme.accent,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          IconButton(
            icon: Icon(
              Icons.chevron_right_rounded,
              color: isCurrentMonth
                  ? AppTheme.divider
                  : AppTheme.accent,
              size: 20,
            ),
            onPressed: isCurrentMonth ? null : _next,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
          ),
        ],
      ),
    );
  }
}
