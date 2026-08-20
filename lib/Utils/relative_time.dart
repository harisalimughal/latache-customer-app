/// How long ago something happened, in words.
///
/// The notification feed and the message list both stamp every row with an age,
/// and they only look like one product if they phrase it the same way. The two
/// forms differ in width, not in wording: [relativeTime] is the long form for
/// the notification rows, [shortRelativeTime] the compact one that has to fit
/// beside a name in a conversation row.
library;

String relativeTime(DateTime time, {DateTime? now}) {
  final Duration age = (now ?? DateTime.now()).difference(time);

  if (age.inMinutes < 1) return 'Just now';
  if (age.inMinutes < 60) return _plural(age.inMinutes, 'minute');
  if (age.inHours < 24) return _plural(age.inHours, 'hour');
  if (age.inDays < 7) return _plural(age.inDays, 'day');
  if (age.inDays < 30) return _plural(age.inDays ~/ 7, 'week');
  if (age.inDays < 365) return _plural(age.inDays ~/ 30, 'month');
  return _plural(age.inDays ~/ 365, 'year');
}

String _plural(int value, String unit) =>
    '$value $unit${value == 1 ? '' : 's'} ago';

/// "2m", "3h", "5d" — for rows where the age rides beside other text.
String shortRelativeTime(DateTime time, {DateTime? now}) {
  final Duration age = (now ?? DateTime.now()).difference(time);

  if (age.inMinutes < 1) return 'now';
  if (age.inMinutes < 60) return '${age.inMinutes}m ago';
  if (age.inHours < 24) return '${age.inHours}h ago';
  if (age.inDays < 7) return '${age.inDays}d ago';
  return '${age.inDays ~/ 7}w ago';
}

/// Day separator inside a conversation ("Today", "Yesterday", or the date).
String chatDayLabel(DateTime time, {DateTime? now}) {
  final DateTime today = _dateOnly(now ?? DateTime.now());
  final int days = today.difference(_dateOnly(time)).inDays;

  if (days == 0) return 'Today';
  if (days == 1) return 'Yesterday';
  if (days < 7) return _weekday(time.weekday);
  return '${time.day}/${time.month}/${time.year}';
}

DateTime _dateOnly(DateTime time) => DateTime(time.year, time.month, time.day);

String _weekday(int weekday) => const [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
][weekday - 1];

/// Wall-clock time on a bubble ("10:00 AM").
String clockTime(DateTime time) {
  final int hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
  final String minute = time.minute.toString().padLeft(2, '0');
  return '$hour:$minute ${time.hour < 12 ? 'AM' : 'PM'}';
}
