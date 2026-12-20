String egp(num v) {
  final text = v % 1 == 0 ? v.toStringAsFixed(0) : v.toStringAsFixed(2);
  return '$text ج.م';
}

String formatDate(DateTime t) {
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final m = t.minute.toString().padLeft(2, '0');
  final period = t.hour >= 12 ? 'م' : 'ص';
  return '${t.day}/${t.month}/${t.year}  $h:$m $period';
}

String formatTime(DateTime t) {
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final m = t.minute.toString().padLeft(2, '0');
  final period = t.hour >= 12 ? 'م' : 'ص';
  return '$h:$m $period';
}