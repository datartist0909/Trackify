import 'package:intl/intl.dart';

class Formatters {
  /// Change this symbol to localize the app (e.g. '€', '₹', '£').
  static const String currencySymbol = '₹';

  static final NumberFormat _currency = NumberFormat.currency(
    symbol: currencySymbol,
    decimalDigits: 2,
  );

  static String currency(double value) => _currency.format(value);

  static String shortDate(DateTime date) =>
      DateFormat('MMM d, yyyy').format(date);

  static String relativeRenewal(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final diff = target.difference(today).inDays;

    if (diff == 0) return 'Renews today';
    if (diff == 1) return 'Renews tomorrow';
    if (diff > 1 && diff <= 30) return 'Renews in $diff days';
    if (diff < 0) return 'Overdue by ${-diff} day${diff == -1 ? '' : 's'}';
    return 'Renews on ${shortDate(date)}';
  }
}

class Categories {
  static const List<String> defaults = [
    'Entertainment',
    'Music',
    'Productivity',
    'Utilities',
    'Health & Fitness',
    'Education',
    'Cloud & Storage',
    'News',
    'Gaming',
    'Other',
  ];
}
