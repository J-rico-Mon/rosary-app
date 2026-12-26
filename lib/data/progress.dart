import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../engine/reminder_plan.dart';
import '../engine/rosary.dart';

String dayKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Consecutive prayed days ending today, or ending yesterday if today
/// isn't prayed yet (so the streak doesn't look broken in the morning).
int streakFrom(Set<String> days, DateTime today) {
  var cursor = DateTime(today.year, today.month, today.day);
  if (!days.contains(dayKey(cursor))) {
    cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
  }
  var count = 0;
  while (days.contains(dayKey(cursor))) {
    count++;
    cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
  }
  return count;
}

/// A rosary that was started and not finished.
class ActiveSession {
  const ActiveSession({
    required this.set,
    required this.step,
    required this.startedAt,
    required this.fatimaPrayer,
  });

  final MysterySetId set;
  final int step;
  final DateTime startedAt;

  /// Kept with the session so the step list can't change under a saved position.
  final bool fatimaPrayer;

  ActiveSession copyWith({int? step}) => ActiveSession(
        set: set,
        step: step ?? this.step,
        startedAt: startedAt,
        fatimaPrayer: fatimaPrayer,
      );

  Map<String, Object> toJson() => {
        'set': set.name,
        'step': step,
        'startedAt': startedAt.toIso8601String(),
        'fatimaPrayer': fatimaPrayer,
      };

  static ActiveSession? fromJson(Map<String, dynamic> json) {
    final set = mysterySetFromName(json['set'] as String?);
    final started = DateTime.tryParse(json['startedAt'] as String? ?? '');
    if (set == null || started == null) return null;
    return ActiveSession(
      set: set,
      step: (json['step'] as num?)?.toInt() ?? 0,
      startedAt: started,
      fatimaPrayer: json['fatimaPrayer'] as bool? ?? true,
    );
  }
}

/// Saves your place after every step, the days you prayed, and settings.
/// Everything stays on the device.
class ProgressStore {
  ProgressStore(this._prefs);

  /// Shared with the content cache, which keeps its own keys.
  SharedPreferences get prefs => _prefs;

  static const _sessionKey = 'activeSession';
  static const _daysKey = 'prayedDays';
  static const _fatimaKey = 'fatimaPrayer';
  static const _textSizeKey = 'textSize';
  static const _languageKey = 'language';
  static const _themeModeKey = 'themeMode';
  static const _reminderOnKey = 'reminderOn';
  static const _reminderMinutesKey = 'reminderMinutes';
  static const _reminderDaysKey = 'reminderDays';

  final SharedPreferences _prefs;

  static Future<ProgressStore> open() async =>
      ProgressStore(await SharedPreferences.getInstance());

  ActiveSession? get active {
    final raw = _prefs.getString(_sessionKey);
    if (raw == null) return null;
    try {
      return ActiveSession.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on FormatException {
      return null;
    }
  }

  Future<void> saveActive(ActiveSession? session) async {
    if (session == null) {
      await _prefs.remove(_sessionKey);
    } else {
      await _prefs.setString(_sessionKey, jsonEncode(session.toJson()));
    }
  }

  Set<String> get prayedDays => (_prefs.getStringList(_daysKey) ?? const []).toSet();

  Future<void> markPrayed(DateTime day) async {
    final days = prayedDays..add(dayKey(day));
    await _prefs.setStringList(_daysKey, days.toList()..sort());
  }

  bool get fatimaPrayer => _prefs.getBool(_fatimaKey) ?? true;

  Future<void> setFatimaPrayer(bool value) => _prefs.setBool(_fatimaKey, value);

  /// 0 small, 1 medium, 2 large.
  int get textSize => _clampSize(_prefs.getInt(_textSizeKey) ?? 1);

  Future<void> setTextSize(int value) => _prefs.setInt(_textSizeKey, _clampSize(value));

  static int _clampSize(int v) => v < 0 ? 0 : (v > 2 ? 2 : v);

  /// The language the person picked, or null if they never picked one.
  String? get language => _prefs.getString(_languageKey);

  Future<void> setLanguage(String code) => _prefs.setString(_languageKey, code);

  /// 'system', 'light' or 'dark'.
  String get themeMode {
    final v = _prefs.getString(_themeModeKey);
    return v == 'light' || v == 'dark' ? v! : 'system';
  }

  Future<void> setThemeMode(String mode) => _prefs.setString(_themeModeKey, mode);

  ReminderSettings get reminder {
    final saved = _prefs.getInt(_reminderMinutesKey);
    final minutes =
        saved == null || saved < 0 || saved >= 24 * 60 ? ReminderSettings.defaultMinutes : saved;
    return ReminderSettings(
      enabled: _prefs.getBool(_reminderOnKey) ?? false,
      minutes: minutes,
      days: ReminderSettings.daysFromMask(_prefs.getInt(_reminderDaysKey) ?? 0x7F),
    );
  }

  Future<void> setReminder(ReminderSettings r) async {
    await _prefs.setBool(_reminderOnKey, r.enabled);
    await _prefs.setInt(_reminderMinutesKey, r.minutes);
    await _prefs.setInt(_reminderDaysKey, r.dayMask);
  }
}
