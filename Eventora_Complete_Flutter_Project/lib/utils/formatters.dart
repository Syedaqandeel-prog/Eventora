import 'package:intl/intl.dart';

class Fmt {
  Fmt._();

  static final NumberFormat _num = NumberFormat('#,##0');

  /// Rs. 500,000
  static String money(double value) => 'Rs. ${_num.format(value.round())}';

  /// 500K / 1.5M
  static String compact(double value) {
    final v = value.abs();
    String body;
    if (v >= 1000000) {
      final m = v / 1000000;
      body = '${m.toStringAsFixed(m == m.roundToDouble() ? 0 : 1)}M';
    } else if (v >= 1000) {
      final k = v / 1000;
      body = '${k.toStringAsFixed(k == k.roundToDouble() ? 0 : 1)}K';
    } else {
      body = v.round().toString();
    }
    return value < 0 ? '-$body' : body;
  }

  /// Rs. 500K
  static String compactMoney(double value) => 'Rs. ${compact(value)}';

  /// 25 Dec, 2026
  static String date(DateTime d) => DateFormat('d MMM, yyyy').format(d);

  /// Fri, 25 Dec 2026
  static String longDate(DateTime d) => DateFormat('EEE, d MMM yyyy').format(d);

  static String percent(double ratio) => '${(ratio * 100).round()}%';
}
