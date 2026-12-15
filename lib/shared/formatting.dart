String formatDuration(int minutes) {
  if (minutes < 60) return '$minutes min';
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  return rest == 0 ? '$hours h' : '$hours h $rest min';
}

String formatCount(int count) {
  String short(double value, String suffix) {
    final text = value >= 10
        ? value.floor().toString()
        : value.toStringAsFixed(1).replaceAll('.0', '');
    return '$text$suffix';
  }

  if (count < 1000) return '$count';
  if (count < 1000000) return short(count / 1000, 'K');
  return short(count / 1000000, 'M');
}

String formatDate(DateTime date) {
  final local = date.toLocal();
  String two(int value) => value.toString().padLeft(2, '0');
  return '${two(local.day)}.${two(local.month)}.${local.year}';
}

String formatRelativeDate(DateTime date, {DateTime? now}) {
  final current = (now ?? DateTime.now()).toLocal();
  final local = date.toLocal();
  final diff = current.difference(local);
  if (diff.inMinutes < 1) return 'just now';
  if (diff.inHours < 1) return '${diff.inMinutes} min ago';
  if (diff.inDays < 1) return '${diff.inHours} h ago';
  if (diff.inDays == 1) return 'yesterday';
  if (diff.inDays < 7) return '${diff.inDays} days ago';
  return formatDate(local);
}
