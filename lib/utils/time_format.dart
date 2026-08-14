String formatMinutes(int minutes) {
  final hours = minutes ~/ 60;
  final mins = minutes % 60;
  return '${hours.toString().padLeft(2, '0')}:${mins.toString().padLeft(2, '0')}';
}

String formatAmPm(int minutes) {
  final hour = (minutes ~/ 60) % 24;
  final display = hour % 12 == 0 ? 12 : hour % 12;
  final period = hour < 12 ? 'am' : 'pm';
  return '$display$period';
}
