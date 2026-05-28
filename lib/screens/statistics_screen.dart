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

class _StatisticsScreenState extends State<StatisticsScreen>
    with SingleTickerProviderStateMixin {
  // Tab controller used to switch between the different statistics views
  late TabController _tabController;
  // Keeps track of the selected section in the pie chart for interaction effects
  int _touchedIndex = -1;

  @override
  void initState() {
    super.initState();
    // Initializes the 3 tabs of the statistics page
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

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
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.accent,
          labelColor: AppTheme.accent,
          unselectedLabelColor: AppTheme.textSecondary,
          indicatorSize: TabBarIndicatorSize.label,
          tabs: const [
            Tab(text: 'Répartition'),
            Tab(text: 'Tendance'),
            Tab(text: 'Détails'),
          ],
        ),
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
          return TabBarView(
            controller: _tabController,
            children: [
              _buildPieChartTab(provider),
              _buildLineChartTab(provider),
              _buildBarChartTab(provider),
            ],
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
          Icon(Icons.bar_chart_rounded,
              size: 80, color: AppTheme.textSecondary),
          SizedBox(height: 16),
          Text(
            'Pas assez de données',
            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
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
  Widget _buildPieChartTab(ExpenseProvider provider) {
    // Retrieves category totals and monthly total for percentage calculations
    final totals = provider.categoryTotals;
    final total = provider.totalThisMonth;

    return ListView(
      padding: const EdgeInsets.all(20),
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
                  color: Colors.white,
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
                          color: Colors.white,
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
        const SizedBox(height: 16),

        // Legend cards showing category amount and percentage contribution
        ...totals.entries.map((entry) {
          final pct = entry.value / total * 100;
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.cardBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: entry.key.color.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: entry.key.color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(entry.key.icon,
                      color: entry.key.color, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.key.label,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: pct / 100,
                          backgroundColor: AppTheme.divider,
                          color: entry.key.color,
                          minHeight: 5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      Formatters.currency(entry.value),
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13),
                    ),
                    Text(
                      '${pct.toStringAsFixed(1)}%',
                      style: TextStyle(
                          color: entry.key.color, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  // Line chart displaying the cumulative spending trend over the month
  Widget _buildLineChartTab(ExpenseProvider provider) {
    final daily = provider.dailyExpenses;
    final daysInMonth = DateTime(
            provider.selectedYear, provider.selectedMonth + 1, 0)
        .day;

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

    return ListView(
      padding: const EdgeInsets.all(20),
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
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Total: ${Formatters.currency(provider.totalThisMonth)}',
                style: const TextStyle(
                    color: AppTheme.accent,
                    fontSize: 20,
                    fontWeight: FontWeight.bold),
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
                      getDrawingHorizontalLine: (_) => FlLine(
                        color: AppTheme.divider,
                        strokeWidth: 1,
                      ),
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
                                color: AppTheme.textSecondary, fontSize: 10),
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
                              const TextStyle(
                                  color: Colors.white, fontSize: 12),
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
        const SizedBox(height: 16),
        _buildWeeklyChart(provider),
      ],
    );
  }

  // Bar chart showing total expenses for each of the last 7 days, with the current day highlighted
  Widget _buildWeeklyChart(ExpenseProvider provider) {
    final weekly = provider.weeklyTotals;
    final days = ['Lu', 'Ma', 'Me', 'Je', 'Ve', 'Sa', 'Di'];
    final now = DateTime.now();
    final dayLabels = List.generate(7, (i) {
      final day = now.subtract(Duration(days: 6 - i));
      return days[day.weekday - 1];
    });

    final maxVal = weekly.reduce((a, b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '7 derniers jours',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 160,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: maxVal * 1.3 + 1,
                barGroups: weekly.asMap().entries.map((e) {
                  return BarChartGroupData(
                    x: e.key,
                    barRods: [
                      BarChartRodData(
                        toY: e.value,
                        color: e.key == 6
                            ? AppTheme.accent
                            : AppTheme.accent.withOpacity(0.5),
                        width: 28,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ],
                  );
                }).toList(),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      getTitlesWidget: (value, _) => Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          dayLabels[value.toInt()],
                          style: const TextStyle(
                              color: AppTheme.textSecondary, fontSize: 11),
                        ),
                      ),
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                gridData: const FlGridData(show: false),
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      return BarTooltipItem(
                        Formatters.currency(rod.toY),
                        const TextStyle(color: Colors.white, fontSize: 11),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }


  // Bar chart showing total expenses for each category, with the highest one highlighted and additional stats cards below
  Widget _buildBarChartTab(ExpenseProvider provider) {
    final totals = provider.categoryTotals;
    if (totals.isEmpty) return _buildEmptyState();

    final maxVal = totals.values.reduce((a, b) => a > b ? a : b);
    final entries = totals.entries.toList();

    return ListView(
      padding: const EdgeInsets.all(20),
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
                'Dépenses par catégorie',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 280,
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceEvenly,
                    maxY: maxVal * 1.3,
                    barGroups: entries.asMap().entries.map((e) {
                      final index = e.key;
                      final entry = e.value;
                      return BarChartGroupData(
                        x: index,
                        barRods: [
                          BarChartRodData(
                            toY: entry.value,
                            gradient: LinearGradient(
                              colors: [
                                entry.key.color.withOpacity(0.7),
                                entry.key.color,
                              ],
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                            ),
                            width: 22,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ],
                      );
                    }).toList(),
                    titlesData: FlTitlesData(
                      leftTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 36,
                          getTitlesWidget: (value, _) {
                            final idx = value.toInt();
                            if (idx >= entries.length) return const SizedBox();
                            return Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Icon(
                                entries[idx].key.icon,
                                color: entries[idx].key.color,
                                size: 16,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      getDrawingHorizontalLine: (_) => FlLine(
                        color: AppTheme.divider,
                        strokeWidth: 1,
                      ),
                    ),
                    barTouchData: BarTouchData(
                      touchTooltipData: BarTouchTooltipData(
                        getTooltipItem: (group, _, rod, __) {
                          final entry = entries[group.x];
                          return BarTooltipItem(
                            '${entry.key.label}\n${Formatters.currency(rod.toY)}',
                            const TextStyle(color: Colors.white, fontSize: 11),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Stats cards
        Row(
          children: [
            _buildStatCard(
              'Plus haute',
              entries.first.key.label,
              Formatters.currency(entries.first.value),
              entries.first.key.color,
              entries.first.key.icon,
            ),
            const SizedBox(width: 12),
            _buildStatCard(
              'Moyenne/catégorie',
              '${totals.length} catégories',
              Formatters.currency(
                  provider.totalThisMonth / totals.length),
              AppTheme.success,
              Icons.analytics_rounded,
            ),
          ],
        ),
      ],
    );
  }

  // Helper method to build a small card showing a specific statistic, used in the bar chart tab for additional insights
  Widget _buildStatCard(
      String label, String sub, String value, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(label,
                style: const TextStyle(
                    color: AppTheme.textSecondary, fontSize: 11)),
            Text(sub,
                style: const TextStyle(color: Colors.white54, fontSize: 11)),
            const SizedBox(height: 4),
            Text(value,
                style: TextStyle(
                    color: color,
                    fontSize: 14,
                    fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
