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

/** One piece of the physical rosary, in the order you pray it. */
export type RosaryPiece = 'crucifix' | 'ourFather' | 'hailMary' | 'centerpiece';

/**
 * Where a step sits on the physical rosary, for drawing it.
 * The introduction strand runs crucifix, Our Father bead, 3 Hail Mary beads, centerpiece.
 * Each decade strand is an Our Father bead and 10 Hail Mary beads.
 * `current`: index of the piece being prayed, or -1 between pieces.
 * `prayed`: how many pieces from the start are already prayed.
 */
export type BeadPosition = {
  strand: 'intro' | 'decade';
  pieces: RosaryPiece[];
  current: number;
  prayed: number;
  decade?: number;
};

export const INTRO_PIECES: RosaryPiece[] = ['crucifix', 'ourFather', 'hailMary', 'hailMary', 'hailMary', 'centerpiece'];
export const DECADE_PIECES: RosaryPiece[] = ['ourFather', ...Array<RosaryPiece>(10).fill('hailMary')];

const CENTERPIECE = INTRO_PIECES.length - 1;

function intro(current: number, prayed: number): BeadPosition {
  return { strand: 'intro', pieces: INTRO_PIECES, current, prayed };
}

function decadeAt(decade: number | undefined, current: number, prayed: number): BeadPosition {
  return { strand: 'decade', pieces: DECADE_PIECES, current, prayed, decade };
}

export function beadPosition(step: Step): BeadPosition | null {
  if (step.kind === 'mystery') return decadeAt(step.decade, -1, 0);

  switch (step.section) {
    case 'opening':
      // Sign of the Cross and Creed on the crucifix, then the first Our Father bead.
      return step.prayer === 'ourFather' ? intro(1, 1) : intro(0, 0);
    case 'intro':
      // Hail Mary beads 1-3 are pieces 2-4; the Glory Be comes after them, before the centerpiece.
      return step.prayer === 'hailMary' ? intro(1 + (step.bead ?? 1), 1 + (step.bead ?? 1)) : intro(-1, CENTERPIECE);
    case 'decade':
      if (step.prayer === 'ourFather') return decadeAt(step.decade, 0, 0);
      if (step.prayer === 'hailMary') return decadeAt(step.decade, step.bead ?? 1, step.bead ?? 1);
      return decadeAt(step.decade, -1, DECADE_PIECES.length);
    case 'closing':
      // The loop ends back at the centerpiece.
      return intro(CENTERPIECE, CENTERPIECE);
  }
}
