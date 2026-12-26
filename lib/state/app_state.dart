import 'package:flutter/widgets.dart';

import '../content/content.dart';
import '../data/content_updates.dart';
import '../data/progress.dart';
import '../data/reminders.dart';
import '../engine/mysteries.dart';
import '../engine/reminder_plan.dart';
import '../engine/rosary.dart';

/// What finishing a rosary produced, for the Complete screen.
class Completion {
  const Completion({required this.set, required this.minutes, required this.hailMarys});

  final MysterySetId set;
  final int minutes;
  final int hailMarys;
}

/// App-wide state: the loaded content and the saved progress.
class AppState extends ChangeNotifier {
  AppState._(this.content, this.store, this._updates);

  static Future<AppState> load() async {
    final store = await ProgressStore.open();
    final updates = ContentUpdates(store.prefs);
    final content = await updates.best(store.language ?? deviceLanguage());
    final state = AppState._(content, store, updates);
    // Look online for newer prayers and text; the app opens without waiting.
    state._checkForContent();
    // Top up the next 30 days of reminders; it must never stop the app from opening.
    if (store.reminder.enabled) state._scheduleReminders();
    return state;
  }

  /// Filipino if the phone is set to Filipino or Tagalog, otherwise English.
  static String deviceLanguage() {
    final code = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    return code == 'fil' || code == 'tl' ? 'fil' : 'en';
  }

  ContentPack content;
  final ProgressStore store;
  final ContentUpdates _updates;

  /// Downloads newer content if there is any and switches to it straight away.
  Future<void> _checkForContent() async {
    final asked = content;
    final fresh = await _updates.check(asked);
    // Ignore it if the language changed while downloading.
    if (fresh == null || !identical(asked, content)) return;
    content = fresh;
    notifyListeners();
    if (store.reminder.enabled) _scheduleReminders();
  }

  Ui get ui => content.ui;

  String get language => content.language;

  Future<void> setLanguage(String code) async {
    if (code == content.language || !supportedLanguages.containsKey(code)) return;
    content = await _updates.best(code);
    await store.setLanguage(code);
    notifyListeners();
    if (store.reminder.enabled) _scheduleReminders();
    _checkForContent();
  }

  /// 'system', 'light' or 'dark'.
  String get themeMode => store.themeMode;

  Future<void> setThemeMode(String mode) async {
    await store.setThemeMode(mode);
    notifyListeners();
  }

  ReminderSettings get reminder => store.reminder;

  /// Saves the reminder and schedules it. When turning it on, asks the phone
  /// for permission first; returns false if the person said no.
  Future<bool> setReminder(ReminderSettings settings) async {
    var allowed = true;
    if (settings.enabled) {
      try {
        allowed = await Reminders.instance.requestPermission();
      } catch (_) {
        allowed = false;
      }
    }
    await store.setReminder(settings);
    notifyListeners();
    await _scheduleReminders();
    return allowed;
  }

  /// The text of one reminder: that day's mysteries and the time of day.
  ScheduledReminder reminderFor(DateTime at) {
    final set = content.mysterySet(mysteriesForDate(at).set).title;
    final period = ui.sub('reminderPeriods', periodOf(at.hour * 60 + at.minute));
    return ScheduledReminder(
      at: at,
      title: ui.s('reminderTitle'),
      body: ui.s('reminderBody', {'set': set, 'period': period}),
    );
  }

  Future<void> _scheduleReminders() async {
    final times = reminderTimes(store.reminder, DateTime.now());
    try {
      await Reminders.instance.replaceAll(
        [for (final t in times.take(Reminders.maxScheduled)) reminderFor(t)],
        channelName: ui.s('reminderChannel'),
      );
    } catch (e) {
      debugPrint('Could not schedule reminders: $e');
    }
  }

  ActiveSession? get active => store.active;

  int get streak => streakFrom(store.prayedDays, DateTime.now());

  Set<String> get prayedDays => store.prayedDays;

  bool get fatimaPrayer => store.fatimaPrayer;

  int get textSize => store.textSize;

  /// The steps for a session, built with the Fatima setting it started with.
  List<RosaryStep> stepsFor(ActiveSession session) =>
      buildRosary(session.set, fatimaPrayer: session.fatimaPrayer);

  /// Resume the open rosary if it is for [set]; otherwise start a new one.
  Future<ActiveSession> startOrResume(MysterySetId set) async {
    final open = active;
    if (open != null && open.set == set) return open;
    final session = ActiveSession(
      set: set,
      step: 0,
      startedAt: DateTime.now(),
      fatimaPrayer: fatimaPrayer,
    );
    await store.saveActive(session);
    notifyListeners();
    return session;
  }

  Future<void> saveStep(ActiveSession session, int step) async {
    await store.saveActive(session.copyWith(step: step));
    notifyListeners();
  }

  Future<Completion> finish(ActiveSession session) async {
    final now = DateTime.now();
    await store.markPrayed(now);
    await store.saveActive(null);
    notifyListeners();
    final minutes = now.difference(session.startedAt).inMinutes;
    final hailMarys = stepsFor(session)
        .whereType<PrayerStep>()
        .where((s) => s.prayer == PrayerId.hailMary)
        .length;
    return Completion(set: session.set, minutes: minutes < 1 ? 1 : minutes, hailMarys: hailMarys);
  }

  Future<void> abandon() async {
    await store.saveActive(null);
    notifyListeners();
  }

  Future<void> setFatimaPrayer(bool value) async {
    await store.setFatimaPrayer(value);
    notifyListeners();
  }

  Future<void> setTextSize(int value) async {
    await store.setTextSize(value);
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState super.notifier, required super.child});

  /// Read and rebuild when state changes.
  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Read without rebuilding, for callbacks.
  static AppState read(BuildContext context) =>
      (context.getElementForInheritedWidgetOfExactType<AppScope>()!.widget as AppScope).notifier!;
}
