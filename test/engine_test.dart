import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rosary_app/content/content.dart';
import 'package:rosary_app/data/progress.dart';
import 'package:rosary_app/engine/liturgical.dart';
import 'package:rosary_app/engine/mysteries.dart';
import 'package:rosary_app/engine/reminder_plan.dart';
import 'package:rosary_app/engine/rosary.dart';

String ymd(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime day(String s) {
  final p = s.split('-').map(int.parse).toList();
  return DateTime(p[0], p[1], p[2]);
}

void main() {
  test('rosary has 79 steps with the Fatima Prayer and 74 without', () {
    expect(buildRosary(MysterySetId.joyful).length, 79);
    expect(buildRosary(MysterySetId.joyful, fatimaPrayer: false).length, 74);
  });

  test('rosary has 53 Hail Marys, 6 Our Fathers and 5 mysteries', () {
    final steps = buildRosary(MysterySetId.glorious);
    int count(PrayerId id) => steps.whereType<PrayerStep>().where((s) => s.prayer == id).length;
    expect(count(PrayerId.hailMary), 53);
    expect(count(PrayerId.ourFather), 6);
    expect(steps.whereType<MysteryStep>().length, 5);
  });

  test('rosary starts with the Sign of the Cross and ends with the closing prayer', () {
    final steps = buildRosary(MysterySetId.luminous);
    expect(steps.first, const PrayerStep(PrayerId.signOfCross, Section.opening));
    final last = steps.last;
    expect(last is PrayerStep && last.prayer == PrayerId.closingPrayer, isTrue);
  });

  test('each decade numbers its Hail Marys 1 to 10', () {
    final steps = buildRosary(MysterySetId.sorrowful);
    for (var decade = 0; decade < 5; decade++) {
      final beads = steps
          .whereType<PrayerStep>()
          .where((s) => s.prayer == PrayerId.hailMary && s.decade == decade)
          .map((s) => s.bead)
          .toList();
      expect(beads, [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]);
    }
  });

  test('clampStep keeps saved positions inside the rosary', () {
    final steps = buildRosary(MysterySetId.joyful);
    expect(clampStep(-3, steps), 0);
    expect(clampStep(500, steps), 78);
    expect(clampStep(double.nan, steps), 0);
    expect(clampStep(12, steps), 12);
  });

  test('Easter dates match known years', () {
    expect(ymd(easterSunday(2025)), '2025-04-20');
    expect(ymd(easterSunday(2026)), '2026-04-05');
    expect(ymd(easterSunday(2027)), '2027-03-28');
    expect(ymd(easterSunday(2028)), '2028-04-16');
  });

  test('Ash Wednesday 2027 is February 10', () {
    expect(ymd(ashWednesday(2027)), '2027-02-10');
  });

  test('First Sunday of Advent matches known years', () {
    expect(ymd(firstSundayOfAdvent(2025)), '2025-11-30');
    expect(ymd(firstSundayOfAdvent(2026)), '2026-11-29');
    expect(ymd(firstSundayOfAdvent(2027)), '2027-11-28');
  });

  test('Baptism of the Lord is the Sunday after January 6', () {
    expect(ymd(baptismOfTheLord(2027)), '2027-01-10');
    expect(ymd(baptismOfTheLord(2028)), '2028-01-09');
  });

  test('seasons', () {
    expect(seasonOf(day('2026-12-13')), Season.advent);
    expect(seasonOf(day('2026-12-27')), Season.christmas);
    expect(seasonOf(day('2027-01-03')), Season.christmas);
    expect(seasonOf(day('2027-01-17')), Season.other);
    expect(seasonOf(day('2027-02-21')), Season.lent);
    expect(seasonOf(day('2027-03-28')), Season.other);
  });

  test('weekday mysteries', () {
    // 2026-12-07 is a Monday.
    const expected = [
      MysterySetId.joyful,
      MysterySetId.sorrowful,
      MysterySetId.glorious,
      MysterySetId.luminous,
      MysterySetId.sorrowful,
      MysterySetId.joyful,
    ];
    for (var i = 0; i < expected.length; i++) {
      expect(mysteriesForDate(DateTime(2026, 12, 7 + i)).set, expected[i]);
    }
  });

  test('Sunday mysteries follow the season rule', () {
    var c = mysteriesForDate(day('2026-12-13'));
    expect([c.set, c.season], [MysterySetId.joyful, Season.advent]);
    c = mysteriesForDate(day('2027-02-21'));
    expect([c.set, c.season], [MysterySetId.sorrowful, Season.lent]);
    c = mysteriesForDate(day('2027-06-06'));
    expect([c.set, c.season], [MysterySetId.glorious, null]);
    c = mysteriesForDate(day('2026-12-13'), seasonRule: false);
    expect([c.set, c.season], [MysterySetId.glorious, null]);
  });

  for (final language in supportedLanguages.keys) {
    test('$language content pack has every prayer, 5 mysteries per set and every UI key', () {
      Map<String, dynamic> read(String name) =>
          jsonDecode(File('assets/content/$language/$name.json').readAsStringSync())
              as Map<String, dynamic>;
      final pack = ContentPack.fromJson(language, read('prayers'), read('mysteries'), read('ui'));
      checkPack(pack);
    });
  }

  test('English and Filipino ui.json have the same keys', () {
    Set<String> keys(String language) =>
        (jsonDecode(File('assets/content/$language/ui.json').readAsStringSync())
                as Map<String, dynamic>)
            .keys
            .toSet();
    expect(keys('fil'), keys('en'));
  });

  test('bead positions follow the physical rosary', () {
    final steps = buildRosary(MysterySetId.joyful);
    List<Object?> at(int i) {
      final p = beadPosition(steps[i]);
      return [p.strand, p.current, p.prayed, p.decade];
    }

    expect(at(0), [Strand.intro, 0, 0, null]); // Sign of the Cross: crucifix
    expect(at(1), [Strand.intro, 0, 0, null]); // Creed: crucifix
    expect(at(2), [Strand.intro, 1, 1, null]); // Our Father bead
    expect(at(3), [Strand.intro, 2, 2, null]); // 1st Hail Mary
    expect(at(5), [Strand.intro, 4, 4, null]); // 3rd Hail Mary
    expect(at(6), [Strand.intro, -1, 5, null]); // Glory Be
    expect(at(7), [Strand.decade, -1, 0, 0]); // mystery
    expect(at(8), [Strand.decade, 0, 0, 0]); // Our Father bead
    expect(at(18), [Strand.decade, 10, 10, 0]); // 10th Hail Mary
    expect(at(19), [Strand.decade, -1, 11, 0]); // Glory Be
    expect(at(steps.length - 2), [Strand.intro, 5, 5, null]); // Hail Holy Queen
    expect(at(steps.length - 1), [Strand.intro, 5, 5, null]); // closing
  });

  test('streak counts consecutive days ending today or yesterday', () {
    final today = DateTime(2026, 12, 10);
    expect(streakFrom({'2026-12-08', '2026-12-09', '2026-12-10'}, today), 3);
    expect(streakFrom({'2026-12-08', '2026-12-09'}, today), 2);
    expect(streakFrom({'2026-12-07', '2026-12-08'}, today), 0);
    expect(streakFrom({'2026-11-30', '2026-12-01'}, DateTime(2026, 12, 1)), 2);
    expect(streakFrom(<String>{}, today), 0);
  });

  test('reminders fall on the picked days, from now on', () {
    // 2026-12-10 is a Thursday, 21:00.
    final now = DateTime(2026, 12, 10, 21);
    const everyDay = ReminderSettings(enabled: true, minutes: 20 * 60);
    final times = reminderTimes(everyDay, now, horizonDays: 7);
    expect(times.first, DateTime(2026, 12, 11, 20)); // today's 8 PM has passed
    expect(times.length, 6);

    final weekdaysOnly = everyDay.copyWith(days: [true, true, true, true, true, false, false]);
    final weekdayTimes = reminderTimes(weekdaysOnly, now, horizonDays: 14);
    expect(weekdayTimes.every((t) => t.weekday <= DateTime.friday), isTrue);
    expect(weekdayTimes.first, DateTime(2026, 12, 11, 20));

    expect(reminderTimes(everyDay.copyWith(enabled: false), now), isEmpty);
    expect(reminderTimes(everyDay.copyWith(days: List.filled(7, false)), now), isEmpty);
  });

  test('reminder days survive saving as bits', () {
    const days = [true, false, true, false, false, true, true];
    const r = ReminderSettings(days: days);
    expect(ReminderSettings.daysFromMask(r.dayMask), days);
    expect(ReminderSettings.daysFromMask(0x7F), List.filled(7, true));
  });

  test('reminder times read like 8:00 PM', () {
    expect(formatTime(20 * 60), '8:00 PM');
    expect(formatTime(6 * 60), '6:00 AM');
    expect(formatTime(0), '12:00 AM');
    expect(formatTime(12 * 60 + 5), '12:05 PM');
    expect(formatTime(21 * 60 + 30), '9:30 PM');
    expect(periodOf(6 * 60), 'morning');
    expect(periodOf(12 * 60), 'midday');
    expect(periodOf(15 * 60), 'afternoon');
    expect(periodOf(20 * 60), 'evening');
  });
}

/// Every prayer present, 5 complete mysteries per set, every UI key the screens read.
void checkPack(ContentPack pack) {
  expect(contentProblems(pack), isEmpty);
  for (final step in buildRosary(MysterySetId.joyful).whereType<PrayerStep>()) {
    expect(pack.prayer(step.prayer).text, isNotEmpty, reason: step.prayer.name);
  }
  for (final id in mysterySets) {
    final set = pack.mysterySet(id);
    expect(set.mysteries.length, 5, reason: id.name);
    for (final m in set.mysteries) {
      expect(
        [m.title, m.fruit, m.scriptureRef, m.scriptureText, m.reflection].every((s) => s.isNotEmpty),
        isTrue,
        reason: m.title,
      );
    }
  }
  // Every key the Flutter screens read exists.
  for (final key in Ui.requiredKeys) {
    expect(pack.ui.raw.containsKey(key), isTrue, reason: key);
  }
}
