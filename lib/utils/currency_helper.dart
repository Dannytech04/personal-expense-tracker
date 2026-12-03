class CurrencyHelper {
  static const Map<String, String> currencySymbols = {
    'NGN': '₦',
    'USD': '\$',
    'EUR': '€',
    'GBP': '£',
  };

  static String getSymbol(String currencyCode) {
    return currencySymbols[currencyCode] ?? '₦';
  }

  static String formatNumber(double value, {bool showDecimals = true}) {
    final bool isNegative = value < 0;
    final double absValue = value.abs();
    final String fixed = absValue.toStringAsFixed(showDecimals ? 2 : 0);
    final List<String> parts = fixed.split('.');
    final String integerPart = parts[0];
    final StringBuffer buffer = StringBuffer();

    for (int i = 0; i < integerPart.length; i++) {
      if (i > 0 && (integerPart.length - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(integerPart[i]);
    }

    final String formattedInt = buffer.toString();
    final String result = showDecimals && parts.length > 1
        ? '$formattedInt.${parts[1]}'
        : formattedInt;

    return isNegative ? '-$result' : result;
  }

  static String formatAmount(
    double amount,
    String currencyCode, {
    bool showDecimals = true,
    bool includeSign = false,
    bool isIncome = true,
  }) {
    final String symbol = getSymbol(currencyCode);
    final String formatted = formatNumber(
      amount.abs(),
      showDecimals: showDecimals,
    );

    if (includeSign) {
      final String sign = isIncome ? '+' : '-';
      return '$sign$symbol$formatted';
    }

    if (amount < 0) {
      return '-$symbol$formatted';
    }

    return '$symbol$formatted';
  }

  static String formatShortDate(DateTime date) {
    const List<String> months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  static String formatMonthYear(DateTime date) {
    const List<String> fullMonths = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    return '${fullMonths[date.month - 1]} ${date.year}';
  }
}