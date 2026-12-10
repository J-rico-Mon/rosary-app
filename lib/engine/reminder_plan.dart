/// When the daily reminder goes off. Pure Dart, so it can be tested without a phone.
class ReminderSettings {
  const ReminderSettings({
    this.enabled = false,
    this.minutes = defaultMinutes,
    this.days = const [true, true, true, true, true, true, true],
  });

  /// 8:00 PM, the design's default.
  static const defaultMinutes = 20 * 60;

  final bool enabled;

  /// Minutes after midnight, local time.
  final int minutes;

  /// Monday first, seven entries.
  final List<bool> days;

  int get hour => minutes ~/ 60;
  int get minute => minutes % 60;

  int get dayCount => days.where((d) => d).length;

  ReminderSettings copyWith({bool? enabled, int? minutes, List<bool>? days}) => ReminderSettings(
        enabled: enabled ?? this.enabled,
        minutes: minutes ?? this.minutes,
        days: days ?? this.days,
      );

  /// Days as bits, Monday = bit 0, for saving.
  int get dayMask {
    var mask = 0;
    for (var i = 0; i < 7; i++) {
      if (i < days.length && days[i]) mask |= 1 << i;
    }
    return mask;
  }

  static List<bool> daysFromMask(int mask) => [for (var i = 0; i < 7; i++) mask & (1 << i) != 0];
}

/// The reminder times from [now] on, for the next [horizonDays] days.
///
/// Each one is scheduled on its own, in local time, so daylight saving
/// changes and the Sunday season rule are always right. The app refreshes
/// this list every time it opens.
List<DateTime> reminderTimes(ReminderSettings settings, DateTime now, {int horizonDays = 30}) {
  if (!settings.enabled || settings.dayCount == 0) return const [];
  final times = <DateTime>[];
  for (var offset = 0; offset < horizonDays; offset++) {
    final at = DateTime(now.year, now.month, now.day + offset, settings.hour, settings.minute);
    if (!at.isAfter(now)) continue;
    if (settings.days[at.weekday - 1]) times.add(at);
  }
  return times;
}

/// 'morning', 'midday', 'afternoon' or 'evening', for the reminder text.
String periodOf(int minutes) {
  final hour = minutes ~/ 60;
  if (hour < 11) return 'morning';
  if (hour < 14) return 'midday';
  if (hour < 18) return 'afternoon';
  return 'evening';
}

/// The design's four quick picks, in minutes after midnight.
const reminderPresets = [6 * 60, 12 * 60, 20 * 60, 21 * 60 + 30];

/// 8:00 PM style, used in both languages.
String formatTime(int minutes) {
  final h = minutes ~/ 60;
  final m = minutes % 60;
  final h12 = h % 12 == 0 ? 12 : h % 12;
  return '$h12:${m.toString().padLeft(2, '0')} ${h < 12 ? 'AM' : 'PM'}';
}
