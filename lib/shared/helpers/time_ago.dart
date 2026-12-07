/// "5 дақ", "3 соат", "2 рӯз" — мисли Instagram.
String timeAgo(DateTime? date) {
  if (date == null) return '';
  final diff = DateTime.now().difference(date.toLocal());
  if (diff.inMinutes < 1) return 'ҳозир';
  if (diff.inHours < 1) return '${diff.inMinutes} дақ';
  if (diff.inDays < 1) return '${diff.inHours} соат';
  if (diff.inDays < 7) return '${diff.inDays} рӯз';
  return '${(diff.inDays / 7).floor()} ҳафта';
}
