/// Just enough of the Roman liturgical calendar to pick Sunday mysteries by season.
/// All dates are local calendar dates; times of day are ignored.
library;

enum Season { advent, christmas, lent, other }

DateTime _date(int year, int month, int day) => DateTime(year, month, day);

DateTime _addDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

/// Day of the week with Sunday = 0 … Saturday = 6 (like JavaScript's getDay).
int sundayFirstWeekday(DateTime date) => date.weekday % 7;

/// Easter Sunday (Gregorian calendar), using the anonymous Gregorian algorithm.
DateTime easterSunday(int year) {
  final a = year % 19;
  final b = year ~/ 100;
  final c = year % 100;
  final d = b ~/ 4;
  final e = b % 4;
  final f = (b + 8) ~/ 25;
  final g = (b - f + 1) ~/ 3;
  final h = (19 * a + b - d - g + 15) % 30;
  final i = c ~/ 4;
  final k = c % 4;
  final l = (32 + 2 * e + 2 * i - h - k) % 7;
  final m = (a + 11 * h + 22 * l) ~/ 451;
  final month = (h + l - 7 * m + 114) ~/ 31;
  final day = ((h + l - 7 * m + 114) % 31) + 1;
  return _date(year, month, day);
}

/// Ash Wednesday is 46 days before Easter.
DateTime ashWednesday(int year) => _addDays(easterSunday(year), -46);

/// First Sunday of Advent: the Sunday falling between November 27 and December 3.
DateTime firstSundayOfAdvent(int year) {
  final christmas = _date(year, 12, 25);
  // The fourth Sunday of Advent is the last Sunday before Christmas (Dec 18–24).
  final weekday = sundayFirstWeekday(christmas);
  final daysBack = weekday == 0 ? 7 : weekday;
  final fourthSunday = _addDays(christmas, -daysBack);
  return _addDays(fourthSunday, -21);
}

/// Baptism of the Lord, which ends the Christmas season: the Sunday after January 6.
DateTime baptismOfTheLord(int year) {
  final epiphany = _date(year, 1, 6);
  final daysToSunday = 7 - sundayFirstWeekday(epiphany);
  return _addDays(epiphany, daysToSunday == 0 ? 7 : daysToSunday);
}

Season seasonOf(DateTime date) {
  final d = _date(date.year, date.month, date.day);
  final year = d.year;
  final christmas = _date(year, 12, 25);

  if (!d.isBefore(firstSundayOfAdvent(year)) && d.isBefore(christmas)) {
    return Season.advent;
  }
  if (!d.isBefore(christmas)) return Season.christmas;
  if (!d.isAfter(baptismOfTheLord(year))) return Season.christmas;

  final easter = easterSunday(year);
  if (!d.isBefore(ashWednesday(year)) && d.isBefore(easter)) return Season.lent;

  return Season.other;
}
