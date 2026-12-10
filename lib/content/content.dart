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

/// Everything one language needs. Adding a language = adding a folder with these files.
class ContentPack {
  const ContentPack({
    required this.language,
    required this.prayers,
    required this.mysteries,
    required this.ui,
  });

  factory ContentPack.fromJson(
    String language,
    Map<String, dynamic> prayersJson,
    Map<String, dynamic> mysteriesJson,
    Map<String, dynamic> uiJson,
  ) {
    return ContentPack(
      language: language,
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

  static Future<ContentPack> load(String language) async {
    Future<Map<String, dynamic>> read(String name) async {
      final text = await rootBundle.loadString('assets/content/$language/$name.json');
      return jsonDecode(text) as Map<String, dynamic>;
    }

    return ContentPack.fromJson(
      language,
      await read('prayers'),
      await read('mysteries'),
      await read('ui'),
    );
  }

  final String language;
  final Map<PrayerId, Prayer> prayers;
  final Map<MysterySetId, MysterySetContent> mysteries;
  final Ui ui;

  Prayer prayer(PrayerId id) => prayers[id]!;

  MysterySetContent mysterySet(MysterySetId id) => mysteries[id]!;
}
