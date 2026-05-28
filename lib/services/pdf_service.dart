import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import '../models/expense.dart';

// service for generating & exporting PDF reports 
class PdfService {
  // generates complete reports in pdf format
  static Future<void> generateExpenseReport({
    required List<Expense> expenses,
    required String period,
    required double totalAmount,
    required Map<ExpenseCategory, double> categoryTotals,
  }) async {
    final pdf = pw.Document();
    final formatter = NumberFormat('#,##0.00', 'fr_FR');
    final dateFormat = DateFormat('dd/MM/yyyy');

    // pdf report colors
    const primaryColor = PdfColor.fromInt(0xFF1A1A2E);
    const accentColor = PdfColor.fromInt(0xFF6C63FF);
    const lightGray = PdfColor.fromInt(0xFFF5F5F5);
    const textGray = PdfColor.fromInt(0xFF666666);

    // adding pdf parts : header, summary, statistics, transactions list, footer
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (context) => pw.Container(
          padding: const pw.EdgeInsets.only(bottom: 16),
          decoration: const pw.BoxDecoration(
            border: pw.Border(
              bottom: pw.BorderSide(color: accentColor, width: 2),
            ),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Smart Expense Tracker',
                    style: pw.TextStyle(
                      fontSize: 22,
                      fontWeight: pw.FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                  pw.Text(
                    'Rapport de dépenses — $period',
                    style: const pw.TextStyle(
                      fontSize: 12,
                      color: textGray,
                    ),
                  ),
                ],
              ),
              pw.Text(
                'Généré le ${dateFormat.format(DateTime.now())}',
                style: const pw.TextStyle(fontSize: 10, color: textGray),
              ),
            ],
          ),
        ),
        build: (context) => [
          pw.SizedBox(height: 24),

          // Summary 
          pw.Container(
            padding: const pw.EdgeInsets.all(20),
            decoration: pw.BoxDecoration(
              color: accentColor,
              borderRadius: pw.BorderRadius.circular(12),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Total des dépenses',
                      style: const pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 12,
                      ),
                    ),
                    pw.Text(
                      '${formatter.format(totalAmount)} MAD',
                      style: pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 28,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      '${expenses.length} transactions',
                      style: const pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 14,
                      ),
                    ),
                    pw.Text(
                      'Moy: ${formatter.format(expenses.isEmpty ? 0 : totalAmount / expenses.length)} MAD',
                      style: const pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          pw.SizedBox(height: 24),

          // Category Statistics
          pw.Text(
            'Répartition par catégorie',
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
              color: primaryColor,
            ),
          ),
          pw.SizedBox(height: 12),

          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
            children: [
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: primaryColor),
                children: [
                  _tableHeader('Catégorie'),
                  _tableHeader('Montant (MAD)'),
                  _tableHeader('% du total'),
                  _tableHeader('Nb transactions'),
                ],
              ),
              ...categoryTotals.entries.map((entry) {
                final percentage = totalAmount > 0
                    ? (entry.value / totalAmount * 100)
                    : 0.0;
                final count = expenses
                    .where((e) => e.category == entry.key)
                    .length;
                return pw.TableRow(
                  decoration: const pw.BoxDecoration(color: lightGray),
                  children: [
                    _tableCell(entry.key.label),
                    _tableCell(formatter.format(entry.value)),
                    _tableCell('${percentage.toStringAsFixed(1)}%'),
                    _tableCell('$count'),
                  ],
                );
              }),
            ],
          ),

          pw.SizedBox(height: 24),

          // Transactions List
          pw.Text(
            'Détail des transactions',
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
              color: primaryColor,
            ),
          ),
          pw.SizedBox(height: 12),

          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
            columnWidths: {
              0: const pw.FlexColumnWidth(2),
              1: const pw.FlexColumnWidth(1.5),
              2: const pw.FlexColumnWidth(1.5),
              3: const pw.FlexColumnWidth(1),
            },
            children: [
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: primaryColor),
                children: [
                  _tableHeader('Titre'),
                  _tableHeader('Catégorie'),
                  _tableHeader('Montant (MAD)'),
                  _tableHeader('Date'),
                ],
              ),
              ...expenses.map((expense) => pw.TableRow(
                children: [
                  _tableCell(expense.title),
                  _tableCell(expense.category.label),
                  _tableCell(formatter.format(expense.amount)),
                  _tableCell(dateFormat.format(expense.date)),
                ],
              )),
            ],
          ),
        ],
        footer: (context) => pw.Container(
          padding: const pw.EdgeInsets.only(top: 12),
          decoration: const pw.BoxDecoration(
            border: pw.Border(
              top: pw.BorderSide(color: PdfColors.grey300),
            ),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'Smart Expense Tracker © ${DateTime.now().year}',
                style: const pw.TextStyle(fontSize: 9, color: textGray),
              ),
              pw.Text(
                'Page ${context.pageNumber} / ${context.pagesCount}',
                style: const pw.TextStyle(fontSize: 9, color: textGray),
              ),
            ],
          ),
        ),
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'depenses_$period.pdf',
    );
  }

  // reusable table header
  static pw.Widget _tableHeader(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          color: PdfColors.white,
          fontWeight: pw.FontWeight.bold,
          fontSize: 10,
        ),
      ),
    );
  }

  // reusable table cell
  static pw.Widget _tableCell(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(text, style: const pw.TextStyle(fontSize: 9)),
    );
  }
}
