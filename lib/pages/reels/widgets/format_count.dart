/// Рақамҳо мисли Instagram: 864 · 7 578 · 434 тыс. · 21,1 млн. 0 — холӣ.
String formatCount(int n) {
  if (n <= 0) return '';
  if (n < 10000) return _grouped(n);
  if (n < 1000000) return '${n ~/ 1000} тыс.';
  final m = n / 1000000;
  final text = m >= 100 ? m.toStringAsFixed(0) : m.toStringAsFixed(1);
  return '${text.replaceAll('.0', '').replaceAll('.', ',')} млн';
}

String _grouped(int n) {
  final s = n.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(' ');
    buf.write(s[i]);
  }
  return buf.toString();
}
