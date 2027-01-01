class AppMarket {
  const AppMarket._();

  static const String countryCode = 'AF';
  static const String countryName = 'Afghanistan';
  static const String defaultCountry = 'Afghanistan';
  // Start with the country only; no city is assumed before the user chooses one.
  static const String defaultLocation = 'Afghanistan';
  static const String callingCode = '+93';
  static const String currencyCode = 'AFN';
  static const String currencySymbol = '؋';

  /// Formats a price with thousands separators and the Afghan Afghani sign.
  /// The demo listings use whole numbers, while decimals are retained when present.
  static String formatPrice(num amount) {
    final isNegative = amount < 0;
    var normalized = amount.abs().toStringAsFixed(2);
    normalized = normalized.replaceFirst(RegExp(r'\.00$'), '');
    normalized = normalized.replaceFirst(RegExp(r'(\.\d)0$'), r'$1');

    final parts = normalized.split('.');
    final whole = parts[0];
    final buffer = StringBuffer();

    for (var index = 0; index < whole.length; index++) {
      if (index > 0 && (whole.length - index) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(whole[index]);
    }

    final fraction = parts.length > 1 ? '.${parts[1]}' : '';
    return '${isNegative ? '-' : ''}${buffer.toString()}$fraction $currencySymbol';
  }
}
