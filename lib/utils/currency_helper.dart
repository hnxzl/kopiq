import 'package:intl/intl.dart';

/// Helper class untuk format currency Indonesia
class CurrencyHelper {
  static final NumberFormat _formatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static final NumberFormat _formatterNoSymbol = NumberFormat('#,###', 'id_ID');

  /// Format angka ke format Rupiah (Rp 50.000)
  static String formatRupiah(num amount) {
    return _formatter.format(amount);
  }

  /// Format angka dengan titik ribuan tanpa simbol (50.000)
  static String formatNumber(num amount) {
    return _formatterNoSymbol.format(amount);
  }

  /// Parse string dengan titik ribuan ke double
  static double parseFormattedNumber(String formatted) {
    final cleaned = formatted.replaceAll(RegExp(r'[^0-9]'), '');
    return double.tryParse(cleaned) ?? 0;
  }

  /// Format harga untuk display singkat (50rb, 1.5jt)
  static String formatShort(num amount) {
    if (amount >= 1000000000) {
      return '${(amount / 1000000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}jt';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(0)}rb';
    }
    return amount.toString();
  }
}
