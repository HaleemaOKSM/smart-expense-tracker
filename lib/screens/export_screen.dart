import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/expense_provider.dart';
import '../models/expense.dart';
import '../services/pdf_service.dart';
import '../utils/theme.dart';
import '../utils/formatters.dart';

class ExportScreen extends StatefulWidget {
  const ExportScreen({super.key});

  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  // Stores export settings chosen by the user
  bool _isExporting = false;
  int _selectedYear = DateTime.now().year;
  int _selectedMonth = DateTime.now().month;
  bool _exportAllMonths = false;

  final _months = [
    'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin',
    'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre',
  ];

  // Generates the PDF report of the selected period
  Future<void> _exportPDF(ExpenseProvider provider) async {
    setState(() => _isExporting = true);
    try {
      List<Expense> expenses;
      String period;

      if (_exportAllMonths) {
        expenses = await provider.getAllExpenses();
        period = 'Complet_${_selectedYear}';
      } else {
        expenses = await provider.getAllExpenses();
        expenses = expenses
            .where((e) =>
                e.date.year == _selectedYear &&
                e.date.month == _selectedMonth)
            .toList();
        period = '${_months[_selectedMonth - 1]}_$_selectedYear';
      }

      if (expenses.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Aucune dépense pour cette période'),
              backgroundColor: AppTheme.warning,
            ),
          );
        }
        return;
      }

      final total = expenses.fold(0.0, (s, e) => s + e.amount);
      final catTotals = <ExpenseCategory, double>{};
      for (final exp in expenses) {
        catTotals[exp.category] =
            (catTotals[exp.category] ?? 0) + exp.amount;
      }

      await PdfService.generateExpenseReport(
        expenses: expenses,
        period: period.replaceAll('_', ' '),
        totalAmount: total,
        categoryTotals: catTotals,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: ${e.toString()}'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  // Builds the export screen layout
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Exporter & Paramètres')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // PDF export options
          _buildSectionTitle('Exporter en PDF'),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.cardBg,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Option to export the whole year
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Toute l\'année',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w600)),
                        Text('Exporter toutes les dépenses',
                            style: TextStyle(
                                color: AppTheme.textSecondary, fontSize: 12)),
                      ],
                    ),
                    Switch(
                      value: _exportAllMonths,
                      onChanged: (v) =>
                          setState(() => _exportAllMonths = v),
                      activeColor: AppTheme.accent,
                    ),
                  ],
                ),
                const Divider(color: AppTheme.divider, height: 24),

                if (!_exportAllMonths) ...[
                  // Choose a specific month
                  const Text('Mois',
                      style: TextStyle(
                          color: AppTheme.textSecondary, fontSize: 12)),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 42,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: 12,
                      itemBuilder: (ctx, i) {
                        final isSelected = i + 1 == _selectedMonth;
                        return GestureDetector(
                          onTap: () =>
                              setState(() => _selectedMonth = i + 1),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppTheme.accent
                                  : AppTheme.divider,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              _months[i].substring(0, 3),
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : AppTheme.textSecondary,
                                fontSize: 13,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Choose the year to export
                const Text('Année',
                    style: TextStyle(
                        color: AppTheme.textSecondary, fontSize: 12)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (final year in [
                      DateTime.now().year - 1,
                      DateTime.now().year
                    ])
                      GestureDetector(
                        onTap: () =>
                            setState(() => _selectedYear = year),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 10),
                          decoration: BoxDecoration(
                            color: _selectedYear == year
                                ? AppTheme.accent
                                : AppTheme.divider,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            year.toString(),
                            style: TextStyle(
                              color: _selectedYear == year
                                  ? Colors.white
                                  : AppTheme.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 20),

                // Small preview of the generated report
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.picture_as_pdf_rounded,
                          color: AppTheme.error, size: 28),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Rapport PDF',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600)),
                          Text(
                            _exportAllMonths
                                ? 'Toutes les dépenses $_selectedYear'
                                : '${_months[_selectedMonth - 1]} $_selectedYear',
                            style: const TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                Consumer<ExpenseProvider>(
                  builder: (ctx, provider, _) => SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: _isExporting
                          ? null
                          : () => _exportPDF(provider),
                      icon: _isExporting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2),
                            )
                          : const Icon(Icons.download_rounded),
                      label: Text(_isExporting
                          ? 'Génération en cours...'
                          : 'Exporter PDF'),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          _buildSectionTitle('À propos'),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.cardBg,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                _buildInfoRow(Icons.info_outline_rounded, 'Version', '1.0.0'),
                const Divider(color: AppTheme.divider, height: 20),
                _buildInfoRow(Icons.code_rounded, 'Développé avec', 'Flutter'),
                const Divider(color: AppTheme.divider, height: 20),
                _buildInfoRow(
                    Icons.storage_rounded, 'Stockage', 'Local (SQLite)'),
              ],
            ),
          ),
        ],
      ),
    );
  }
  // Reusable section title widget
  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  // Displays a label-value information row
  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.accent, size: 20),
        const SizedBox(width: 12),
        Text(label,
            style: const TextStyle(color: AppTheme.textSecondary)),
        const Spacer(),
        Text(value,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
