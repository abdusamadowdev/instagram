/// Рақамҳо мисли Instagram: 1234 → «1,234», 15300 → «15.3K», 2100000 → «2.1M».
/// [compact] — барои профил ва reels; бе он — барои «1,234 likes».
String formatCount(int value, {bool compact = false}) {
  if (compact && value >= 10000) {
    String short(double v, String suffix) {
      final text = v >= 100 ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
      return '${text.endsWith('.0') ? text.substring(0, text.length - 2) : text}$suffix';
    }

    if (value >= 1000000) return short(value / 1000000, 'M');
    return short(value / 1000, 'K');
  }
  final digits = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}
