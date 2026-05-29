import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/expense_provider.dart';
import '../models/expense.dart';
import '../utils/theme.dart';
import '../utils/formatters.dart';
import '../widgets/month_selector.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  // Keeps track of the selected section in the pie chart for interaction effects
  int _touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistiques'),
        actions: [
          Consumer<ExpenseProvider>(
            // Month selector allowing statistics to be filtered by period. It updates the provider's selected month and year, which triggers a refresh of the displayed data.
            builder: (context, provider, _) => MonthSelector(
              year: provider.selectedYear,
              month: provider.selectedMonth,
              onChanged: (year, month) => provider.changeMonth(year, month),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Consumer<ExpenseProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppTheme.accent),
            );
          }

          if (provider.expenses.isEmpty) {
            return _buildEmptyState();
          }
          // Navigation between the three statistics sections
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Pie chart showing expense distribution by category
                _buildPieChart(provider),

                const SizedBox(height: 24),

                // Monthly spending trend chart
                _buildLineChart(provider),
              ],
            ),
          );
        },
      ),
    );
  }

  // Friendly placeholder shown when there isn't enough data for charts
  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.bar_chart_rounded,
            size: 80,
            color: AppTheme.textSecondary,
          ),
          SizedBox(height: 16),
          Text(
            'Pas assez de données',
            style: TextStyle(
              color: AppTheme.accent,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Ajoutez des dépenses pour voir les statistiques',
            style: TextStyle(color: AppTheme.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // Pie chart screen showing how expenses are distributed across categories
  Widget _buildPieChart(ExpenseProvider provider) {
    // Retrieves category totals and monthly total for percentage calculations
    final totals = provider.categoryTotals;
    final total = provider.totalThisMonth;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.cardBg,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              const Text(
                'Répartition des dépenses',
                style: TextStyle(
                  color: AppTheme.accent,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 250,
                // Interactive pie chart: tapping a section enlarges it and shows details
                child: PieChart(
                  PieChartData(
                    pieTouchData: PieTouchData(
                      // Updates the selected chart section when the user interacts with the pie chart
                      touchCallback: (event, response) {
                        setState(() {
                          if (!event.isInterestedForInteractions ||
                              response == null ||
                              response.touchedSection == null) {
                            _touchedIndex = -1;
                            return;
                          }
                          _touchedIndex =
                              response.touchedSection!.touchedSectionIndex;
                        });
                      },
                    ),
                    sections: totals.entries.toList().asMap().entries.map((e) {
                      final index = e.key;
                      final entry = e.value;
                      final isTouched = index == _touchedIndex;
                      final pct = (entry.value / total * 100);
                      return PieChartSectionData(
                        color: entry.key.color,
                        value: entry.value,
                        title: isTouched
                            ? '${pct.toStringAsFixed(1)}%'
                            : pct >= 8
                            ? '${pct.toInt()}%'
                            : '',
                        radius: isTouched ? 90 : 75,
                        titleStyle: const TextStyle(
                          color: Color.fromARGB(255, 255, 255, 255),
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      );
                    }).toList(),
                    sectionsSpace: 3,
                    centerSpaceRadius: 55,
                    centerSpaceColor: AppTheme.cardBg,
                  ),
                ),
              ),
            ],
          ),
        ),
     ],
    );
  }

  // Line chart displaying the cumulative spending trend over the month
  Widget _buildLineChart(ExpenseProvider provider) {
    final daily = provider.dailyExpenses;
    final daysInMonth = DateTime(
      provider.selectedYear,
      provider.selectedMonth + 1,
      0,
    ).day;

    // Builds cumulative spending points day by day for the graph
    final spots = <FlSpot>[];
    double cumulative = 0;
    for (int d = 1; d <= daysInMonth; d++) {
      cumulative += daily[d] ?? 0;
      if (daily.containsKey(d)) {
        spots.add(FlSpot(d.toDouble(), cumulative));
      }
    }

    if (spots.isEmpty) {
      return _buildEmptyState();
    }

    // Calculates the graph upper limit to keep chart spacing clean
    final maxY = spots.map((s) => s.y).reduce((a, b) => a > b ? a : b) * 1.2;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.cardBg,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Évolution cumulée du mois',
                style: TextStyle(
                  color: AppTheme.accent,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Total: ${Formatters.currency(provider.totalThisMonth)}',
                style: const TextStyle(
                  color: Color.fromARGB(255, 5, 0, 101),
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 220,
                // Main line chart visualizing monthly spending evolution
                child: LineChart(
                  LineChartData(
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      horizontalInterval: maxY / 4,
                      getDrawingHorizontalLine: (_) =>
                          FlLine(color: AppTheme.divider, strokeWidth: 1),
                    ),
                    titlesData: FlTitlesData(
                      leftTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 24,
                          interval: (daysInMonth / 5).roundToDouble(),
                          getTitlesWidget: (value, _) => Text(
                            value.toInt().toString(),
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    minX: 1,
                    maxX: daysInMonth.toDouble(),
                    minY: 0,
                    maxY: maxY,
                    lineBarsData: [
                      LineChartBarData(
                        spots: spots,
                        isCurved: true,
                        color: AppTheme.accent,
                        barWidth: 3,
                        dotData: const FlDotData(show: false),
                        belowBarData: BarAreaData(
                          show: true,
                          gradient: LinearGradient(
                            colors: [
                              AppTheme.accent.withOpacity(0.3),
                              AppTheme.accent.withOpacity(0.0),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                    ],
                    // Custom tooltip displayed when touching a point on the line chart
                    lineTouchData: LineTouchData(
                      touchTooltipData: LineTouchTooltipData(
                        getTooltipItems: (touchedSpots) {
                          return touchedSpots.map((spot) {
                            return LineTooltipItem(
                              'Jour ${spot.x.toInt()}\n${Formatters.currency(spot.y)}',
                              const TextStyle(color: AppTheme.accent, fontSize: 12),
                            );
                          }).toList();
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}