import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../engine/rosary.dart';

class Prayer {
  const Prayer({required this.title, required this.text});

  factory Prayer.fromJson(Map<String, dynamic> json) =>
      Prayer(title: json['title'] as String, text: json['text'] as String);

  final String title;
  final String text;
}

class Mystery {
  const Mystery({
    required this.title,
    required this.fruit,
    required this.scriptureRef,
    required this.scriptureText,
    required this.reflection,
  });

  factory Mystery.fromJson(Map<String, dynamic> json) {
    final scripture = json['scripture'] as Map<String, dynamic>;
    return Mystery(
      title: json['title'] as String,
      fruit: json['fruit'] as String,
      scriptureRef: scripture['ref'] as String,
      scriptureText: scripture['text'] as String,
      reflection: json['reflection'] as String,
    );
  }

  final String title;
  final String fruit;
  final String scriptureRef;
  final String scriptureText;
  final String reflection;
}

class MysterySetContent {
  const MysterySetContent({required this.title, required this.mysteries});

  factory MysterySetContent.fromJson(Map<String, dynamic> json) => MysterySetContent(
        title: json['title'] as String,
        mysteries: (json['mysteries'] as List)
            .map((m) => Mystery.fromJson(m as Map<String, dynamic>))
            .toList(),
      );

  final String title;
  final List<Mystery> mysteries;
}

/// Languages the app ships, by code, with each name written in that language.
const Map<String, String> supportedLanguages = {'en': 'English', 'fil': 'Filipino'};

/// Replace {name} placeholders in a UI string.
String fill(String template, Map<String, Object> values) =>
    template.replaceAllMapped(RegExp(r'\{(\w+)\}'), (m) => '${values[m.group(1)] ?? ''}');

/// UI strings for one language, read from ui.json.
class Ui {
  const Ui(this.raw);

  final Map<String, dynamic> raw;

  /// Keys the screens read. The content test checks every language has them.
  static const requiredKeys = [
    'start', 'resume', 'resumeHint', 'startOver', 'next', 'back', 'finish', 'done',
    'complete', 'completeBody', 'decade', 'ofTen', 'ofThree', 'seasonNote', 'ordinals',
    'introIntentions', 'seasons', 'weekdays', 'close', 'todaysMysteries',
    'tabHome', 'tabPray', 'tabPrayers', 'tabMe', 'goodMorning', 'goodAfternoon',
    'goodEvening', 'months', 'dateLine', 'todayMeta', 'continueTitle', 'yourWeek',
    'dayStreak', 'noStreak', 'weekdayLetters', 'chooseMysteries', 'suggestedToday',
    'setDays', 'setShort', 'todayPrefix', 'sessionOptions', 'includeFatima', 'beginSet',
    'openingPrayers', 'closingPrayers', 'mysteryLabel', 'fruitLine', 'scripture',
    'reflection', 'tapToContinue', 'tapToBegin', 'leaveTitle', 'leaveBody', 'keepPraying',
    'leave', 'textSize', 'textSizes', 'endSession', 'completeMeta', 'minutesShort',
    'prayed', 'decades', 'hailMarys', 'prayersTitle', 'meTitle', 'comingNext', 'stepOf',
    'language', 'dailyReminder', 'off', 'reminderQuestion', 'reminderIntro', 'reminderPickTime',
    'reminderSlots', 'repeatOn', 'everyDay', 'noDays', 'daysAWeek', 'reminderTitle', 'reminderBody',
    'reminderPeriods', 'reminderChannel', 'remindMe', 'notNow', 'reminderTurnOff', 'reminderSaved',
    'reminderDenied', 'appearance', 'themeModes', 'customTime', 'customTimeHint',
  ];

  /// A string, with {placeholders} filled in.
  String s(String key, [Map<String, Object> values = const {}]) =>
      fill((raw[key] as String?) ?? key, values);

  List<String> list(String key) => ((raw[key] as List?) ?? const []).cast<String>();

  /// A string inside a nested object, such as setDays.joyful.
  String sub(String key, String name) =>
      ((raw[key] as Map<String, dynamic>?)?[name] as String?) ?? name;
}

/// The content format this build of the app understands. Raise it only when a
/// change to the JSON files needs new app code; older apps then keep their copy.
const supportedContentSchema = 1;

/// Everything one language needs. Adding a language = adding a folder with these files.
class ContentPack {
  const ContentPack({
    required this.language,
    required this.prayers,
    required this.mysteries,
    required this.ui,
    this.version = 0,
  });

  factory ContentPack.fromJson(
    String language,
    Map<String, dynamic> prayersJson,
    Map<String, dynamic> mysteriesJson,
    Map<String, dynamic> uiJson, {
    int version = 0,
  }) {
    return ContentPack(
      language: language,
      version: version,
      prayers: {
        for (final id in PrayerId.values)
          if (prayersJson[id.name] != null)
            id: Prayer.fromJson(prayersJson[id.name] as Map<String, dynamic>),
      },
      mysteries: {
        for (final id in MysterySetId.values)
          if (mysteriesJson[id.name] != null)
            id: MysterySetContent.fromJson(mysteriesJson[id.name] as Map<String, dynamic>),
      },
      ui: Ui(uiJson),
    );
  }

  /// Builds a pack from the three files' text, or returns null if any file is
  /// broken or anything the app needs is missing. Used for downloaded updates,
  /// so a bad edit online can never break the app.
  static ContentPack? tryParse(
    String language,
    String prayersText,
    String mysteriesText,
    String uiText, {
    int version = 0,
  }) {
    try {
      final pack = ContentPack.fromJson(
        language,
        jsonDecode(prayersText) as Map<String, dynamic>,
        jsonDecode(mysteriesText) as Map<String, dynamic>,
        jsonDecode(uiText) as Map<String, dynamic>,
        version: version,
      );
      return contentProblems(pack).isEmpty ? pack : null;
    } catch (_) {
      return null;
    }
  }

  /// The content that shipped inside the app.
  static Future<ContentPack> load(String language) async {
    Future<Map<String, dynamic>> read(String path) async =>
        jsonDecode(await rootBundle.loadString(path)) as Map<String, dynamic>;

    final manifest = await read('assets/content/manifest.json');
    return ContentPack.fromJson(
      language,
      await read('assets/content/$language/prayers.json'),
      await read('assets/content/$language/mysteries.json'),
      await read('assets/content/$language/ui.json'),
      version: (manifest['version'] as num?)?.toInt() ?? 0,
    );
  }

  final String language;

  /// The content version from manifest.json. Higher is newer.
  final int version;
  final Map<PrayerId, Prayer> prayers;
  final Map<MysterySetId, MysterySetContent> mysteries;
  final Ui ui;

  Prayer prayer(PrayerId id) => prayers[id]!;

  MysterySetContent mysterySet(MysterySetId id) => mysteries[id]!;
}

/// What is missing or empty in [pack]. Empty means the app can use it.
List<String> contentProblems(ContentPack pack) {
  final problems = <String>[];
  for (final id in PrayerId.values) {
    final prayer = pack.prayers[id];
    if (prayer == null || prayer.title.isEmpty || prayer.text.isEmpty) {
      problems.add('prayer ${id.name}');
    }
  }
  for (final id in MysterySetId.values) {
    final set = pack.mysteries[id];
    if (set == null || set.title.isEmpty || set.mysteries.length != 5) {
      problems.add('mysteries ${id.name}');
      continue;
    }
    for (final m in set.mysteries) {
      if ([m.title, m.fruit, m.scriptureRef, m.scriptureText, m.reflection].any((s) => s.isEmpty)) {
        problems.add('mystery ${m.title}');
      }
    }
  }
  for (final key in Ui.requiredKeys) {
    if (!pack.ui.raw.containsKey(key)) problems.add('ui $key');
  }
  return problems;
}
