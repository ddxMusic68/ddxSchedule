String formatTime(int minutes) {
  final hours = minutes ~/ 60;
  final mins = minutes % 60;
  final displayHour = hours % 12 == 0 ? 12 : hours % 12;
  final period = hours < 12 ? 'AM' : 'PM';
  return '$displayHour:${mins.toString().padLeft(2, '0')} $period';
}

String formatAmPm(int minutes) {
  final hour = (minutes ~/ 60) % 24;
  final display = hour % 12 == 0 ? 12 : hour % 12;
  final period = hour < 12 ? 'am' : 'pm';
  return '$display$period';
}

String formatDuration(int minutes) {
  final hours = minutes ~/ 60;
  final mins = minutes % 60;
  if (hours == 0) return '$mins min';
  if (mins == 0) return '$hours h';
  return '$hours h $mins min';
}
