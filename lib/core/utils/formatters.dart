String _two(int v) => v.toString().padLeft(2, '0');

/// HH:mm:ss en hora local.
String formatTime(DateTime t) {
  final l = t.toLocal();
  return '${_two(l.hour)}:${_two(l.minute)}:${_two(l.second)}';
}

String formatDistance(double meters) {
  if (meters < 1000) return '${meters.round()} m';
  return '${(meters / 1000).toStringAsFixed(1)} km';
}

String formatDuration(double seconds) {
  final totalMin = (seconds / 60).ceil();
  if (totalMin < 60) return '$totalMin min';
  final h = totalMin ~/ 60;
  final m = totalMin % 60;
  return '$h h ${_two(m)} min';
}

String formatCoord(double v) => v.toStringAsFixed(5);
