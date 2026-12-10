import 'liturgical.dart';
import 'rosary.dart';

/// Index = Sunday-first weekday: 0 Sunday … 6 Saturday.
const List<MysterySetId> byWeekday = [
  MysterySetId.glorious, // Sunday
  MysterySetId.joyful, // Monday
  MysterySetId.sorrowful, // Tuesday
  MysterySetId.glorious, // Wednesday
  MysterySetId.luminous, // Thursday
  MysterySetId.sorrowful, // Friday
  MysterySetId.joyful, // Saturday
];

class MysteryChoice {
  const MysteryChoice(this.set, [this.season]);

  final MysterySetId set;

  /// Set when the season rule changed the usual Sunday choice.
  final Season? season;
}

/// The mysteries for a given day.
/// With the season rule on, Sundays of Advent and Christmas use the Joyful
/// mysteries and Sundays of Lent use the Sorrowful mysteries.
MysteryChoice mysteriesForDate(DateTime date, {bool seasonRule = true}) {
  final weekday = sundayFirstWeekday(date);
  final usual = byWeekday[weekday];
  if (!seasonRule || weekday != 0) return MysteryChoice(usual);

  final season = seasonOf(date);
  if (season == Season.advent || season == Season.christmas) {
    return MysteryChoice(MysterySetId.joyful, season);
  }
  if (season == Season.lent) return MysteryChoice(MysterySetId.sorrowful, season);
  return MysteryChoice(usual);
}
