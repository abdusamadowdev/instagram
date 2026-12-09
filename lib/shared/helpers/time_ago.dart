/// Вақт мисли Instagram (кӯтоҳ): «now», «5m», «3h», «2d», «4w».
/// Дар stories, chat ва шарҳҳо.
String timeAgo(DateTime? date) {
  if (date == null) return '';
  final diff = DateTime.now().difference(date.toLocal());
  if (diff.inMinutes < 1) return 'now';
  if (diff.inHours < 1) return '${diff.inMinutes}m';
  if (diff.inDays < 1) return '${diff.inHours}h';
  if (diff.inDays < 7) return '${diff.inDays}d';
  return '${(diff.inDays / 7).floor()}w';
}

const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// Вақт мисли Instagram (дароз) — зери пост: «5 minutes ago», «2 days ago», «March 3».
String timeAgoLong(DateTime? date) {
  if (date == null) return '';
  final local = date.toLocal();
  final diff = DateTime.now().difference(local);
  String plural(int n, String word) => '$n $word${n == 1 ? '' : 's'} ago';
  if (diff.inMinutes < 1) return 'Just now';
  if (diff.inHours < 1) return plural(diff.inMinutes, 'minute');
  if (diff.inDays < 1) return plural(diff.inHours, 'hour');
  if (diff.inDays < 7) return plural(diff.inDays, 'day');
  final month = _months[local.month - 1];
  return local.year == DateTime.now().year
      ? '$month ${local.day}'
      : '$month ${local.day}, ${local.year}';
}
