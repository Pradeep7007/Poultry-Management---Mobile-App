import 'package:intl/intl.dart';

class AppFormatters {
  static final _numberFormat = NumberFormat('#,##,###', 'en_IN');
  static final _currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 2);

  static String formatNumber(num value) {
    if (value is int) {
       return _numberFormat.format(value);
    } else if (value is double) {
       // If it's a double but effectively an integer
       if (value == value.toInt()) {
         return _numberFormat.format(value.toInt());
       }
       // We can use a custom format for double without currency if needed, 
       // but typically we can just format it with max 2 decimals.
       return NumberFormat('#,##,###.##', 'en_IN').format(value);
    }
    return value.toString();
  }

  static String formatCurrency(double value) {
    return _currencyFormat.format(value);
  }
}
