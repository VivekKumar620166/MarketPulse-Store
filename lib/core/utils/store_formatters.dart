import 'package:intl/intl.dart';

class StoreFormatters {
  StoreFormatters._();

  static final NumberFormat _usd = NumberFormat.currency(locale: 'en_US', symbol: '\$');
  static final DateFormat _shortDate = DateFormat('dd MMM, HH:mm');

  static String formatUsd(double amount) => _usd.format(amount);

  static String formatTimestamp(DateTime dt) => _shortDate.format(dt);

  static String formatPercentSaved(double listPrice, double netPrice) {
    if (listPrice <= 0 || netPrice >= listPrice) return '0%';
    final pct = ((listPrice - netPrice) / listPrice) * 100;
    return '${pct.round()}% OFF';
  }
}
