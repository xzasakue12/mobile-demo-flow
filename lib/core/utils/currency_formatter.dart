import 'package:intl/intl.dart';

class CurrencyFormatter {
  static final NumberFormat _thbFormat = NumberFormat('#,##0.00', 'en_US');
  static final DateFormat _dateTimeFormat = DateFormat('dd MMM yyyy, HH:mm');

  static String formatThb(double amount, {bool showSign = false}) {
    final formatted = _thbFormat.format(amount.abs());
    if (showSign) {
      final prefix = amount >= 0 ? '+฿' : '-฿';
      return '$prefix$formatted';
    }
    return amount < 0 ? '-฿$formatted' : '฿$formatted';
  }

  static String formatDateTime(DateTime dateTime) {
    return _dateTimeFormat.format(dateTime);
  }

  static String generateReferenceId({DateTime? now}) {
    final dt = now ?? DateTime.now();
    final y = dt.year.toString().substring(2);
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final tail = (dt.millisecondsSinceEpoch % 1000000).toString().padLeft(
      6,
      '0',
    );
    return 'PF$y$m$d-$tail';
  }
}
