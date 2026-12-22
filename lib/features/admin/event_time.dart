import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nimbus/core/theme/nimbus_theme.dart';

/// Minutes after midnight for labels such as `10:30 AM`, `2 PM` or `14:05`.
/// A label without AM or PM is read as a 24-hour time. Returns null when the
/// label is not a time.
int? clockMinutes(String label) {
  final match = RegExp(
    r'^\s*(\d{1,2})(?::(\d{2}))?\s*([aApP][mM])?\s*$',
  ).firstMatch(label);
  if (match == null) return null;
  var hour = int.parse(match[1]!);
  final minute = int.parse(match[2] ?? '0');
  final period = match[3]?.toUpperCase();
  if (minute > 59) return null;
  if (period == null) {
    if (hour > 23) return null;
  } else {
    if (hour < 1 || hour > 12) return null;
    hour = hour % 12 + (period == 'PM' ? 12 : 0);
  }
  return hour * 60 + minute;
}

/// Why `start` to `end` cannot be an event time, or null when it can.
String? timeError(String start, String end) {
  final from = clockMinutes(start), to = clockMinutes(end);
  if (from == null || to == null) return 'Enter a start and end time.';
  if (to <= from) return 'The end time must be after the start time.';
  return null;
}

/// `1H 48M` from [now] until [end], or null when [end] has passed.
String? timeLeft(String now, String end) {
  final from = clockMinutes(now), to = clockMinutes(end);
  if (from == null || to == null || to <= from) return null;
  final left = to - from;
  return '${left ~/ 60}H ${(left % 60).toString().padLeft(2, '0')}M';
}

/// `Sat 20 Dec`, the way events print their day.
String dayLabel(DateTime date) => DateFormat('EEE d MMM').format(date);

/// Reads a label such as `Sat 20 Dec` back into a date in [year].
DateTime? parseDay(String label, int year) {
  try {
    final day = DateFormat('EEE d MMM').parseLoose(label.trim());
    return DateTime(year, day.month, day.day);
  } on FormatException {
    return null;
  }
}

String timeLabel(BuildContext context, TimeOfDay time) =>
    MaterialLocalizations.of(
      context,
    ).formatTimeOfDay(time, alwaysUse24HourFormat: false);

TimeOfDay? parseTime(String label) {
  final minutes = clockMinutes(label);
  return minutes == null
      ? null
      : TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
}

/// A dated calendar or clock dialog in the Nimbus colours with square corners.
Widget pickerTheme(BuildContext context, Widget? child) {
  final n = context.n;
  final base = Theme.of(context);
  const square = RoundedRectangleBorder();
  return Theme(
    data: base.copyWith(
      colorScheme: ColorScheme(
        brightness: base.brightness,
        primary: n.accent,
        onPrimary: n.dark ? n.bg : n.paper,
        secondary: n.accent,
        onSecondary: n.paper,
        error: n.danger,
        onError: n.paper,
        surface: n.paper,
        onSurface: n.ink,
      ),
      dialogTheme: DialogThemeData(backgroundColor: n.paper, shape: square),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: n.paper,
        shape: square,
        headerBackgroundColor: n.ink,
        headerForegroundColor: n.paper,
        dayShape: const WidgetStatePropertyAll(RoundedRectangleBorder()),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: n.paper,
        shape: square,
        hourMinuteShape: square,
        dayPeriodShape: square,
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: n.ink, shape: square),
      ),
    ),
    child: child!,
  );
}
