import 'package:intl/intl.dart';

class CurrencyUtils {
  static const String currencySymbol = 'ر.س'; // Saudi Riyal symbol
  static const String currencyCode = 'SAR';
  
  // Format price with SAR currency
  static String formatPrice(double amount) {
    final formatter = NumberFormat.currency(
      symbol: currencySymbol,
      decimalDigits: 2,
      locale: 'ar_SA',
    );
    return formatter.format(amount);
  }
  
  // Format price per hour
  static String formatPricePerHour(double amount, [String? locale]) {
    if (locale == 'ar') {
      return '${formatPrice(amount)}/ساعة';
    }
    return '${formatPrice(amount)}/hr';
  }
  
  // Simple format without full locale
  static String formatSimple(double amount) {
    return '$currencySymbol ${amount.toStringAsFixed(2)}';
  }
}
