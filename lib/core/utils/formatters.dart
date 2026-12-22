import 'package:intl/intl.dart';

final DateFormat _clock = DateFormat.Hm();
final DateFormat _dateTime = DateFormat('d MMM yyyy, HH:mm');
final DateFormat _day = DateFormat('d MMM');

String formatClock(DateTime value) => _clock.format(value.toLocal());

String formatDateTime(DateTime value) => _dateTime.format(value.toLocal());

String formatDay(DateTime value) => _day.format(value.toLocal());

String relativeTime(DateTime value, {DateTime? now}) {
  final reference = (now ?? DateTime.now()).toUtc();
  final target = value.toUtc();
  final difference = reference.difference(target);

  if (difference.isNegative) return 'just now';
  if (difference.inSeconds < 45) return 'just now';
  if (difference.inMinutes < 60) {
    final minutes = difference.inMinutes;
    return '$minutes min ago';
  }
  if (difference.inHours < 24) {
    final hours = difference.inHours;
    return '$hours h ago';
  }
  if (difference.inDays == 1) return 'yesterday';
  if (difference.inDays < 7) return '${difference.inDays} days ago';
  return formatDay(target);
}

String formatMetric(double? value, {int decimals = 1, String suffix = ''}) {
  if (value == null) return '--';
  final text = value.toStringAsFixed(decimals);
  return suffix.isEmpty ? text : '$text $suffix';
}

String formatInt(int? value, {String suffix = ''}) {
  if (value == null) return '--';
  return suffix.isEmpty ? '$value' : '$value $suffix';
}

String formatDurationLabel(Duration duration) {
  final seconds = duration.inSeconds;
  if (seconds < 60) return '${seconds}s';
  return '${duration.inMinutes}m';
}

String timeLabelFor(DateTime? dt) {
  if (dt == null) return '--:-- WIB';
  final DateTime local = dt.toLocal();
  final String hh = local.hour.toString().padLeft(2, '0');
  final String mm = local.minute.toString().padLeft(2, '0');
  return '$hh:$mm WIB';
}

String formatTimestampToTime(String timestamp) {
  if (timestamp.isEmpty) return '--:--';

  try {
    DateTime dateTime = DateTime.parse(timestamp);
    return DateFormat.Hm().format(dateTime);
  } catch (e) {
    return '--:--';
  }
}
