/// The rosary as a flat list of steps. Text, bead and audio views all read the
/// same list, so moving in one view moves the others.
library;

enum PrayerId {
  signOfCross,
  apostlesCreed,
  ourFather,
  hailMary,
  gloryBe,
  fatimaPrayer,
  hailHolyQueen,
  closingPrayer,
}

enum MysterySetId { joyful, sorrowful, glorious, luminous }

/// The order sets are listed in the app.
const List<MysterySetId> mysterySets = [
  MysterySetId.joyful,
  MysterySetId.sorrowful,
  MysterySetId.glorious,
  MysterySetId.luminous,
];

MysterySetId? mysterySetFromName(String? name) {
  for (final set in MysterySetId.values) {
    if (set.name == name) return set;
  }
  return null;
}

/// 'intro' = the three Hail Marys before the decades.
enum Section { opening, intro, decade, closing }

sealed class RosaryStep {
  const RosaryStep();

  /// The decade (0-4) this step belongs to, or null outside the decades.
  int? get decade;
}

class PrayerStep extends RosaryStep {
  const PrayerStep(this.prayer, this.section, {this.decade, this.bead});

  final PrayerId prayer;
  final Section section;
  @override
  final int? decade;

  /// 1-based position on a run of beads: 1-10 in a decade, 1-3 in the intro.
  final int? bead;

  @override
  bool operator ==(Object other) =>
      other is PrayerStep &&
      other.prayer == prayer &&
      other.section == section &&
      other.decade == decade &&
      other.bead == bead;

  @override
  int get hashCode => Object.hash(prayer, section, decade, bead);

  @override
  String toString() => 'PrayerStep($prayer, $section, decade: $decade, bead: $bead)';
}

class MysteryStep extends RosaryStep {
  const MysteryStep(this.set, this.decade);

  final MysterySetId set;
  @override
  final int decade;

  @override
  bool operator ==(Object other) =>
      other is MysteryStep && other.set == set && other.decade == decade;

  @override
  int get hashCode => Object.hash(set, decade);
}

List<RosaryStep> buildRosary(MysterySetId set, {bool fatimaPrayer = true}) {
  final steps = <RosaryStep>[
    const PrayerStep(PrayerId.signOfCross, Section.opening),
    const PrayerStep(PrayerId.apostlesCreed, Section.opening),
    const PrayerStep(PrayerId.ourFather, Section.opening),
  ];

  for (var bead = 1; bead <= 3; bead++) {
    steps.add(PrayerStep(PrayerId.hailMary, Section.intro, bead: bead));
  }
  steps.add(const PrayerStep(PrayerId.gloryBe, Section.intro));

  for (var decade = 0; decade < 5; decade++) {
    steps.add(MysteryStep(set, decade));
    steps.add(PrayerStep(PrayerId.ourFather, Section.decade, decade: decade));
    for (var bead = 1; bead <= 10; bead++) {
      steps.add(PrayerStep(PrayerId.hailMary, Section.decade, decade: decade, bead: bead));
    }
    steps.add(PrayerStep(PrayerId.gloryBe, Section.decade, decade: decade));
    if (fatimaPrayer) {
      steps.add(PrayerStep(PrayerId.fatimaPrayer, Section.decade, decade: decade));
    }
  }

  steps.add(const PrayerStep(PrayerId.hailHolyQueen, Section.closing));
  steps.add(const PrayerStep(PrayerId.closingPrayer, Section.closing));
  return steps;
}

/// Clamp a saved position so an old session can never point past the end.
int clampStep(num index, List<RosaryStep> steps) {
  if (index.isNaN || index.isInfinite || index < 0) return 0;
  final whole = index.floor();
  return whole > steps.length - 1 ? steps.length - 1 : whole;
}

/// One piece of the physical rosary, in the order you pray it.
enum RosaryPiece { crucifix, ourFather, hailMary, centerpiece }

enum Strand { intro, decade }

/// Where a step sits on the physical rosary, for drawing it.
/// The introduction strand runs crucifix, Our Father bead, 3 Hail Mary beads, centerpiece.
/// Each decade strand is an Our Father bead and 10 Hail Mary beads.
class BeadPosition {
  const BeadPosition({
    required this.strand,
    required this.pieces,
    required this.current,
    required this.prayed,
    this.decade,
  });

  final Strand strand;
  final List<RosaryPiece> pieces;

  /// Index of the piece being prayed, or -1 between pieces.
  final int current;

  /// How many pieces from the start are already prayed.
  final int prayed;
  final int? decade;
}

const List<RosaryPiece> introPieces = [
  RosaryPiece.crucifix,
  RosaryPiece.ourFather,
  RosaryPiece.hailMary,
  RosaryPiece.hailMary,
  RosaryPiece.hailMary,
  RosaryPiece.centerpiece,
];

const List<RosaryPiece> decadePieces = [
  RosaryPiece.ourFather,
  RosaryPiece.hailMary,
  RosaryPiece.hailMary,
  RosaryPiece.hailMary,
  RosaryPiece.hailMary,
  RosaryPiece.hailMary,
  RosaryPiece.hailMary,
  RosaryPiece.hailMary,
  RosaryPiece.hailMary,
  RosaryPiece.hailMary,
  RosaryPiece.hailMary,
];

const int _centerpiece = 5;

BeadPosition _intro(int current, int prayed) => BeadPosition(
    strand: Strand.intro, pieces: introPieces, current: current, prayed: prayed);

BeadPosition _decadeAt(int? decade, int current, int prayed) => BeadPosition(
    strand: Strand.decade,
    pieces: decadePieces,
    current: current,
    prayed: prayed,
    decade: decade);

BeadPosition beadPosition(RosaryStep step) {
  switch (step) {
    case final MysteryStep m:
      return _decadeAt(m.decade, -1, 0);
    case final PrayerStep p:
      switch (p.section) {
        case Section.opening:
          // Sign of the Cross and Creed on the crucifix, then the first Our Father bead.
          return p.prayer == PrayerId.ourFather ? _intro(1, 1) : _intro(0, 0);
        case Section.intro:
          // Hail Mary beads 1-3 are pieces 2-4; the Glory Be comes after them, before the centerpiece.
          if (p.prayer == PrayerId.hailMary) {
            final bead = p.bead ?? 1;
            return _intro(1 + bead, 1 + bead);
          }
          return _intro(-1, _centerpiece);
        case Section.decade:
          if (p.prayer == PrayerId.ourFather) return _decadeAt(p.decade, 0, 0);
          if (p.prayer == PrayerId.hailMary) {
            final bead = p.bead ?? 1;
            return _decadeAt(p.decade, bead, bead);
          }
          return _decadeAt(p.decade, -1, decadePieces.length);
        case Section.closing:
          // The loop ends back at the centerpiece.
          return _intro(_centerpiece, _centerpiece);
      }
  }
}
