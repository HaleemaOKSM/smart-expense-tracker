import 'package:intl/intl.dart';

// Utility class for formatting currency, dates, and other display values in a consistent way across the app
class Formatters {
  static final _currencyFormatter = NumberFormat('#,##0.00', 'fr_FR');
  static final _dateFormatter = DateFormat('dd MMM yyyy', 'fr_FR');
  static final _shortDateFormatter = DateFormat('dd MMM', 'fr_FR');
  static final _monthFormatter = DateFormat('MMMM yyyy', 'fr_FR');
  static final _dayFormatter = DateFormat('EEEE', 'fr_FR');

  static String currency(double amount, {String symbol = 'MAD'}) {
    return '${_currencyFormatter.format(amount)} $symbol';
  }

  static String date(DateTime date) => _dateFormatter.format(date);
  static String shortDate(DateTime date) => _shortDateFormatter.format(date);
  static String month(DateTime date) => _monthFormatter.format(date);
  static String dayName(DateTime date) => _dayFormatter.format(date);

  static String monthName(int month) {
    final months = [
      'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin',
      'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre',
    ];
    return months[month - 1];
  }

  static String relativeDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays == 0) return "Aujourd'hui";
    if (diff.inDays == 1) return 'Hier';
    if (diff.inDays < 7) return 'Il y a ${diff.inDays} jours';
    return _dateFormatter.format(date);
  }
}
