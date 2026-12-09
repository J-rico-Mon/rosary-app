import type { MysterySetId } from '../content/types';
import { seasonOf, type Season } from './liturgical';

/** Index = Date.getDay(): 0 Sunday … 6 Saturday. */
const BY_WEEKDAY: MysterySetId[] = [
  'glorious', // Sunday
  'joyful', // Monday
  'sorrowful', // Tuesday
  'glorious', // Wednesday
  'luminous', // Thursday
  'sorrowful', // Friday
  'joyful', // Saturday
];

export type MysteryChoice = {
  set: MysterySetId;
  /** Set when the season rule changed the usual Sunday choice. */
  season?: Exclude<Season, 'other'>;
};

/**
 * The mysteries for a given day.
 * With the season rule on, Sundays of Advent and Christmas use the Joyful mysteries
 * and Sundays of Lent use the Sorrowful mysteries.
 */
export function mysteriesForDate(date: Date, seasonRule = true): MysteryChoice {
  const weekday = date.getDay();
  const usual = BY_WEEKDAY[weekday];
  if (!seasonRule || weekday !== 0) return { set: usual };

  const season = seasonOf(date);
  if (season === 'advent' || season === 'christmas') return { set: 'joyful', season };
  if (season === 'lent') return { set: 'sorrowful', season };
  return { set: usual };
}
