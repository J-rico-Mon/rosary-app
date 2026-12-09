import type { MysterySetId, PrayerId } from '../content/types';

/**
 * One step of a devotion. Text, bead and audio views all read the same list,
 * so moving in one view moves the others.
 */
export type Step =
  | {
      kind: 'prayer';
      prayer: PrayerId;
      /** 'intro' = the three Hail Marys before the decades. */
      section: 'opening' | 'intro' | 'decade' | 'closing';
      /** 0-4 when inside a decade. */
      decade?: number;
      /** 1-based position on a run of beads: 1-10 in a decade, 1-3 in the intro. */
      bead?: number;
    }
  | {
      kind: 'mystery';
      set: MysterySetId;
      /** 0-4 */
      decade: number;
    };

export type RosaryOptions = {
  fatimaPrayer: boolean;
};

export const DEFAULT_OPTIONS: RosaryOptions = { fatimaPrayer: true };

export function buildRosary(set: MysterySetId, options: RosaryOptions = DEFAULT_OPTIONS): Step[] {
  const steps: Step[] = [
    { kind: 'prayer', prayer: 'signOfCross', section: 'opening' },
    { kind: 'prayer', prayer: 'apostlesCreed', section: 'opening' },
    { kind: 'prayer', prayer: 'ourFather', section: 'opening' },
  ];

  for (let bead = 1; bead <= 3; bead++) {
    steps.push({ kind: 'prayer', prayer: 'hailMary', section: 'intro', bead });
  }
  steps.push({ kind: 'prayer', prayer: 'gloryBe', section: 'intro' });

  for (let decade = 0; decade < 5; decade++) {
    steps.push({ kind: 'mystery', set, decade });
    steps.push({ kind: 'prayer', prayer: 'ourFather', section: 'decade', decade });
    for (let bead = 1; bead <= 10; bead++) {
      steps.push({ kind: 'prayer', prayer: 'hailMary', section: 'decade', decade, bead });
    }
    steps.push({ kind: 'prayer', prayer: 'gloryBe', section: 'decade', decade });
    if (options.fatimaPrayer) {
      steps.push({ kind: 'prayer', prayer: 'fatimaPrayer', section: 'decade', decade });
    }
  }

  steps.push({ kind: 'prayer', prayer: 'hailHolyQueen', section: 'closing' });
  steps.push({ kind: 'prayer', prayer: 'closingPrayer', section: 'closing' });

  return steps;
}

/** The decade (0-4) a step belongs to, or undefined outside the decades. */
export function decadeOf(step: Step): number | undefined {
  return step.decade;
}

/** Clamp a saved position so an old session can never point past the end. */
export function clampStep(index: number, steps: Step[]): number {
  if (!Number.isFinite(index) || index < 0) return 0;
  return Math.min(Math.floor(index), steps.length - 1);
}
