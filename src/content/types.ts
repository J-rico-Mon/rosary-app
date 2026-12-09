export type PrayerId =
  | 'signOfCross'
  | 'apostlesCreed'
  | 'ourFather'
  | 'hailMary'
  | 'gloryBe'
  | 'fatimaPrayer'
  | 'hailHolyQueen'
  | 'closingPrayer';

export type MysterySetId = 'joyful' | 'sorrowful' | 'glorious' | 'luminous';

export const MYSTERY_SETS: MysterySetId[] = ['joyful', 'luminous', 'sorrowful', 'glorious'];

export type Prayer = { title: string; text: string };

export type Mystery = {
  title: string;
  fruit: string;
  scripture: { ref: string; text: string };
  reflection: string;
};

export type MysterySet = { title: string; mysteries: Mystery[] };

export type UiStrings = {
  appName: string;
  today: string;
  todaysMysteries: string;
  pickAnother: string;
  start: string;
  resume: string;
  resumeHint: string;
  startOver: string;
  next: string;
  back: string;
  finish: string;
  done: string;
  complete: string;
  completeBody: string;
  decade: string;
  ofTen: string;
  ofThree: string;
  fruit: string;
  seasonNote: string;
  ordinals: string[];
  introIntentions: string[];
  seasons: { advent: string; christmas: string; lent: string };
  weekdays: string[];
  settings: string;
  beadPosition: string;
  beadPositionHint: string;
  beadTop: string;
  beadTopHint: string;
  beadLeft: string;
  beadLeftHint: string;
  close: string;
};

/** Everything one language needs. Adding a language = adding a folder with these files. */
export type ContentPack = {
  language: string;
  prayers: Record<PrayerId, Prayer>;
  mysteries: Record<MysterySetId, MysterySet>;
  ui: UiStrings;
};
