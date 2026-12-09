/**
 * Just enough of the Roman liturgical calendar to pick Sunday mysteries by season.
 * All dates are local calendar dates; times of day are ignored.
 */

export type Season = 'advent' | 'christmas' | 'lent' | 'other';

function dateOnly(year: number, month: number, day: number): Date {
  return new Date(year, month - 1, day);
}

function addDays(date: Date, days: number): Date {
  return new Date(date.getFullYear(), date.getMonth(), date.getDate() + days);
}

function sameOrAfter(a: Date, b: Date): boolean {
  return a.getTime() >= b.getTime();
}

/** Easter Sunday (Gregorian calendar), using the anonymous Gregorian algorithm. */
export function easterSunday(year: number): Date {
  const a = year % 19;
  const b = Math.floor(year / 100);
  const c = year % 100;
  const d = Math.floor(b / 4);
  const e = b % 4;
  const f = Math.floor((b + 8) / 25);
  const g = Math.floor((b - f + 1) / 3);
  const h = (19 * a + b - d - g + 15) % 30;
  const i = Math.floor(c / 4);
  const k = c % 4;
  const l = (32 + 2 * e + 2 * i - h - k) % 7;
  const m = Math.floor((a + 11 * h + 22 * l) / 451);
  const month = Math.floor((h + l - 7 * m + 114) / 31);
  const day = ((h + l - 7 * m + 114) % 31) + 1;
  return dateOnly(year, month, day);
}

/** Ash Wednesday is 46 days before Easter. */
export function ashWednesday(year: number): Date {
  return addDays(easterSunday(year), -46);
}

/** First Sunday of Advent: the Sunday falling between November 27 and December 3. */
export function firstSundayOfAdvent(year: number): Date {
  const christmas = dateOnly(year, 12, 25);
  // Fourth Sunday of Advent is the last Sunday before Christmas (Dec 18–24).
  const daysBack = christmas.getDay() === 0 ? 7 : christmas.getDay();
  const fourthSunday = addDays(christmas, -daysBack);
  return addDays(fourthSunday, -21);
}

/**
 * Baptism of the Lord, which ends the Christmas season: the Sunday after January 6.
 * (Where Epiphany is moved to a Sunday, some countries keep it a day later; close enough for picking mysteries.)
 */
export function baptismOfTheLord(year: number): Date {
  const epiphany = dateOnly(year, 1, 6);
  const daysToSunday = 7 - epiphany.getDay();
  return addDays(epiphany, daysToSunday === 0 ? 7 : daysToSunday);
}

export function seasonOf(date: Date): Season {
  const d = dateOnly(date.getFullYear(), date.getMonth() + 1, date.getDate());
  const year = d.getFullYear();

  if (sameOrAfter(d, firstSundayOfAdvent(year)) && d.getTime() < dateOnly(year, 12, 25).getTime()) {
    return 'advent';
  }
  if (sameOrAfter(d, dateOnly(year, 12, 25))) return 'christmas';
  if (d.getTime() <= baptismOfTheLord(year).getTime()) return 'christmas';

  const easter = easterSunday(year);
  if (sameOrAfter(d, ashWednesday(year)) && d.getTime() < easter.getTime()) return 'lent';

  return 'other';
}
