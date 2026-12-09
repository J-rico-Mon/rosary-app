/// <reference types="node" />

import assert from 'node:assert/strict';
import { test } from 'node:test';

import { getContentPack } from '../content';
import { MYSTERY_SETS } from '../content/types';
import { ashWednesday, baptismOfTheLord, easterSunday, firstSundayOfAdvent, seasonOf } from './liturgical';
import { mysteriesForDate } from './mysteries';
import { beadPosition, buildRosary, clampStep } from './rosary';

const ymd = (d: Date) =>
  `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
const day = (s: string) => {
  const [y, m, d] = s.split('-').map(Number);
  return new Date(y, m - 1, d);
};

test('rosary has 79 steps with the Fatima Prayer and 74 without', () => {
  assert.equal(buildRosary('joyful').length, 79);
  assert.equal(buildRosary('joyful', { fatimaPrayer: false }).length, 74);
});

test('rosary has 53 Hail Marys, 6 Our Fathers and 5 mysteries', () => {
  const steps = buildRosary('glorious');
  const count = (id: string) => steps.filter((s) => s.kind === 'prayer' && s.prayer === id).length;
  assert.equal(count('hailMary'), 53);
  assert.equal(count('ourFather'), 6);
  assert.equal(steps.filter((s) => s.kind === 'mystery').length, 5);
});

test('rosary starts with the Sign of the Cross and ends with the closing prayer', () => {
  const steps = buildRosary('luminous');
  assert.deepEqual(steps[0], { kind: 'prayer', prayer: 'signOfCross', section: 'opening' });
  const last = steps.at(-1);
  assert.ok(last && last.kind === 'prayer' && last.prayer === 'closingPrayer');
});

test('each decade numbers its Hail Marys 1 to 10', () => {
  const steps = buildRosary('sorrowful');
  for (let decade = 0; decade < 5; decade++) {
    const beads = steps
      .filter((s) => s.kind === 'prayer' && s.prayer === 'hailMary' && s.decade === decade)
      .map((s) => (s.kind === 'prayer' ? s.bead : undefined));
    assert.deepEqual(beads, [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]);
  }
});

test('clampStep keeps saved positions inside the rosary', () => {
  const steps = buildRosary('joyful');
  assert.equal(clampStep(-3, steps), 0);
  assert.equal(clampStep(500, steps), 78);
  assert.equal(clampStep(Number.NaN, steps), 0);
  assert.equal(clampStep(12, steps), 12);
});

test('Easter dates match known years', () => {
  assert.equal(ymd(easterSunday(2025)), '2025-04-20');
  assert.equal(ymd(easterSunday(2026)), '2026-04-05');
  assert.equal(ymd(easterSunday(2027)), '2027-03-28');
  assert.equal(ymd(easterSunday(2028)), '2028-04-16');
});

test('Ash Wednesday 2027 is February 10', () => {
  assert.equal(ymd(ashWednesday(2027)), '2027-02-10');
});

test('First Sunday of Advent matches known years', () => {
  assert.equal(ymd(firstSundayOfAdvent(2025)), '2025-11-30');
  assert.equal(ymd(firstSundayOfAdvent(2026)), '2026-11-29');
  assert.equal(ymd(firstSundayOfAdvent(2027)), '2027-11-28');
});

test('Baptism of the Lord is the Sunday after January 6', () => {
  assert.equal(ymd(baptismOfTheLord(2027)), '2027-01-10');
  assert.equal(ymd(baptismOfTheLord(2028)), '2028-01-09');
});

test('seasons', () => {
  assert.equal(seasonOf(day('2026-12-13')), 'advent');
  assert.equal(seasonOf(day('2026-12-27')), 'christmas');
  assert.equal(seasonOf(day('2027-01-03')), 'christmas');
  assert.equal(seasonOf(day('2027-01-17')), 'other');
  assert.equal(seasonOf(day('2027-02-21')), 'lent');
  assert.equal(seasonOf(day('2027-03-28')), 'other');
});

test('weekday mysteries', () => {
  // 2026-12-07 is a Monday.
  const expected = ['joyful', 'sorrowful', 'glorious', 'luminous', 'sorrowful', 'joyful'];
  expected.forEach((set, i) => {
    assert.equal(mysteriesForDate(day(`2026-12-${String(7 + i).padStart(2, '0')}`)).set, set);
  });
});

test('Sunday mysteries follow the season rule', () => {
  assert.deepEqual(mysteriesForDate(day('2026-12-13')), { set: 'joyful', season: 'advent' });
  assert.deepEqual(mysteriesForDate(day('2027-02-21')), { set: 'sorrowful', season: 'lent' });
  assert.deepEqual(mysteriesForDate(day('2027-06-06')), { set: 'glorious' });
  assert.deepEqual(mysteriesForDate(day('2026-12-13'), false), { set: 'glorious' });
});

test('English content pack has every prayer and 5 complete mysteries per set', () => {
  const pack = getContentPack('en');
  for (const step of buildRosary('joyful')) {
    if (step.kind === 'prayer') assert.ok(pack.prayers[step.prayer]?.text, step.prayer);
  }
  for (const id of MYSTERY_SETS) {
    const set = pack.mysteries[id];
    assert.equal(set.mysteries.length, 5, id);
    for (const m of set.mysteries) {
      assert.ok(m.title && m.fruit && m.scripture.ref && m.scripture.text && m.reflection, m.title);
    }
  }
});
test('bead positions follow the physical rosary', () => {
  const steps = buildRosary('joyful');
  const at = (i: number) => {
    const p = beadPosition(steps[i]);
    return p ? { strand: p.strand, current: p.current, prayed: p.prayed, decade: p.decade } : null;
  };
  assert.deepEqual(at(0), { strand: 'intro', current: 0, prayed: 0, decade: undefined }); // Sign of the Cross: crucifix
  assert.deepEqual(at(1), { strand: 'intro', current: 0, prayed: 0, decade: undefined }); // Creed: crucifix
  assert.deepEqual(at(2), { strand: 'intro', current: 1, prayed: 1, decade: undefined }); // Our Father bead
  assert.deepEqual(at(3), { strand: 'intro', current: 2, prayed: 2, decade: undefined }); // 1st Hail Mary
  assert.deepEqual(at(5), { strand: 'intro', current: 4, prayed: 4, decade: undefined }); // 3rd Hail Mary
  assert.deepEqual(at(6), { strand: 'intro', current: -1, prayed: 5, decade: undefined }); // Glory Be
  assert.deepEqual(at(7), { strand: 'decade', current: -1, prayed: 0, decade: 0 }); // mystery
  assert.deepEqual(at(8), { strand: 'decade', current: 0, prayed: 0, decade: 0 }); // Our Father bead
  assert.deepEqual(at(18), { strand: 'decade', current: 10, prayed: 10, decade: 0 }); // 10th Hail Mary
  assert.deepEqual(at(19), { strand: 'decade', current: -1, prayed: 11, decade: 0 }); // Glory Be
  assert.deepEqual(at(steps.length - 2), { strand: 'intro', current: 5, prayed: 5, decade: undefined }); // Hail Holy Queen
  assert.deepEqual(at(steps.length - 1), { strand: 'intro', current: 5, prayed: 5, decade: undefined }); // closing
});

test('every step has a place on the rosary', () => {
  for (const step of buildRosary('glorious')) assert.ok(beadPosition(step), JSON.stringify(step));
});
