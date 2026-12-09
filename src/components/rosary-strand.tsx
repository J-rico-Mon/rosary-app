import { useId } from 'react';
import { View } from 'react-native';
import Svg, { Circle, Defs, Ellipse, G, Line, LinearGradient, Path, RadialGradient, Stop } from 'react-native-svg';

import { useColorScheme } from '@/hooks/use-color-scheme';
import { useTheme } from '@/hooks/use-theme';
import type { BeadPosition, RosaryPiece } from '@/engine/rosary';

export type StrandOrientation = 'horizontal' | 'vertical';

// Sizes in points.
const SMALL_R = 9; // Hail Mary bead
const LARGE_R = 12; // Our Father bead
const CROSS_H = 36; // crucifix, upright
const CROSS_W = 22;
const MEDAL_RX = 9; // centerpiece, an upright oval medal
const MEDAL_RY = 12;
const CURRENT_SCALE = 1.3;
const BEAD_GAP = 8; // space between two Hail Mary beads
const CORD_GAP = 14; // longer stretch of cord around the larger pieces
const PAD = 8;

/** The strip the strand is drawn in: wide enough for the upright crucifix and an enlarged bead. */
export const STRAND_THICKNESS = Math.max(CROSS_H, LARGE_R * 2 * CURRENT_SCALE) + PAD * 2;

/** Half the size of a piece along the strand. */
function half(piece: RosaryPiece, horizontal: boolean): number {
  switch (piece) {
    case 'crucifix':
      return (horizontal ? CROSS_W : CROSS_H) / 2;
    case 'centerpiece':
      return horizontal ? MEDAL_RX : MEDAL_RY;
    case 'ourFather':
      return LARGE_R;
    case 'hailMary':
      return SMALL_R;
  }
}

function layout(pieces: RosaryPiece[], horizontal: boolean) {
  const centres: number[] = [];
  let edge = PAD;
  pieces.forEach((piece, i) => {
    const prev = pieces[i - 1];
    if (i > 0) edge += prev === 'hailMary' && piece === 'hailMary' ? BEAD_GAP : CORD_GAP;
    const h = half(piece, horizontal);
    centres.push(edge + h);
    edge += 2 * h;
  });
  // Extra room at the end so an enlarged last bead is not clipped.
  return { centres, length: edge + SMALL_R * (CURRENT_SCALE - 1) + PAD };
}

const PALETTE = {
  light: { pearlHi: '#FFFFFF', pearlLo: '#CFC6B7', cord: '#B7AE9F', metalHi: '#F3E6C4', metalLo: '#A88C55' },
  dark: { pearlHi: '#6A665F', pearlLo: '#2C2A27', cord: '#55514B', metalHi: '#E2D2A6', metalLo: '#7D6A44' },
} as const;

type Props = { position: BeadPosition; orientation: StrandOrientation };

export function RosaryStrand({ position, orientation }: Props) {
  const c = useTheme();
  const p = PALETTE[useColorScheme() === 'dark' ? 'dark' : 'light'];
  const id = useId().replace(/:/g, '');
  const horizontal = orientation === 'horizontal';

  const { centres, length } = layout(position.pieces, horizontal);
  const mid = STRAND_THICKNESS / 2;
  const at = (t: number) => (horizontal ? { x: t, y: mid } : { x: mid, y: t });
  const width = horizontal ? length : STRAND_THICKNESS;
  const height = horizontal ? STRAND_THICKNESS : length;
  const first = at(centres[0]);
  const last = at(centres.at(-1) ?? centres[0]);

  const currentPiece = position.current >= 0 ? position.pieces[position.current] : undefined;
  const label =
    currentPiece === 'crucifix'
      ? 'Crucifix'
      : currentPiece === 'centerpiece'
        ? 'Centerpiece'
        : currentPiece === 'ourFather'
          ? 'Our Father bead'
          : currentPiece === 'hailMary'
            ? `Hail Mary bead ${position.current - position.pieces.indexOf('hailMary') + 1}`
            : `${position.prayed} of ${position.pieces.length} prayed`;

  return (
    <View accessible accessibilityLabel={label} style={{ width, height }}>
      <Svg width={width} height={height}>
        <Defs>
          <RadialGradient id={`${id}glass`} cx="35%" cy="30%" r="75%">
            <Stop offset="0" stopColor="#FFFFFF" stopOpacity="0.85" />
            <Stop offset="0.35" stopColor={c.accent} stopOpacity="1" />
            <Stop offset="1" stopColor={c.accent} stopOpacity="1" />
          </RadialGradient>
          <RadialGradient id={`${id}pearl`} cx="35%" cy="30%" r="75%">
            <Stop offset="0" stopColor={p.pearlHi} stopOpacity="1" />
            <Stop offset="1" stopColor={p.pearlLo} stopOpacity="1" />
          </RadialGradient>
          <LinearGradient id={`${id}metal`} x1="0" y1="0" x2="1" y2="1">
            <Stop offset="0" stopColor={p.metalHi} stopOpacity="1" />
            <Stop offset="1" stopColor={p.metalLo} stopOpacity="1" />
          </LinearGradient>
        </Defs>

        {/* The cord the beads are strung on */}
        <Line x1={first.x} y1={first.y} x2={last.x} y2={last.y} stroke={p.cord} strokeWidth={1.5} strokeLinecap="round" />

        {position.pieces.map((piece, i) => {
          const { x, y } = at(centres[i]);
          const isCurrent = i === position.current;
          const prayed = i < position.prayed && !isCurrent;

          if (piece === 'crucifix') {
            return <Crucifix key={i} x={x} y={y} fill={`url(#${id}metal)`} halo={isCurrent ? c.accent : undefined} />;
          }
          if (piece === 'centerpiece') {
            return (
              <Centerpiece
                key={i}
                x={x}
                y={y}
                fill={`url(#${id}metal)`}
                rim={p.metalLo}
                halo={isCurrent ? c.accent : undefined}
              />
            );
          }
          const base = piece === 'ourFather' ? LARGE_R : SMALL_R;
          const r = isCurrent ? base * CURRENT_SCALE : base;
          return (
            <Bead
              key={i}
              x={x}
              y={y}
              r={r}
              fill={prayed || isCurrent ? `url(#${id}glass)` : `url(#${id}pearl)`}
              halo={isCurrent ? c.accent : undefined}
              dim={prayed}
            />
          );
        })}
      </Svg>
    </View>
  );
}

function Bead({ x, y, r, fill, halo, dim }: { x: number; y: number; r: number; fill: string; halo?: string; dim: boolean }) {
  return (
    <G>
      {halo ? <Circle cx={x} cy={y} r={r + 4} fill={halo} opacity={0.18} /> : null}
      <Circle cx={x} cy={y} r={r} fill={fill} opacity={dim ? 0.7 : 1} />
      {/* A small glint so the bead reads as round and polished */}
      <Circle cx={x - r * 0.35} cy={y - r * 0.38} r={r * 0.22} fill="#FFFFFF" opacity={0.55} />
    </G>
  );
}

/** An upright Latin cross centred on (x, y); the crossbar sits a third of the way down. */
function Crucifix({ x, y, fill, halo }: { x: number; y: number; fill: string; halo?: string }) {
  const bar = 5; // thickness of the arms
  const top = y - CROSS_H / 2;
  const armY = top + CROSS_H / 3 - bar / 2;
  const d = [
    `M${x - bar / 2} ${top}`,
    `H${x + bar / 2}`,
    `V${armY}`,
    `H${x + CROSS_W / 2}`,
    `V${armY + bar}`,
    `H${x + bar / 2}`,
    `V${top + CROSS_H}`,
    `H${x - bar / 2}`,
    `V${armY + bar}`,
    `H${x - CROSS_W / 2}`,
    `V${armY}`,
    `H${x - bar / 2}`,
    'Z',
  ].join(' ');
  return (
    <G>
      {halo ? <Ellipse cx={x} cy={y} rx={CROSS_W / 2 + 6} ry={CROSS_H / 2 + 3} fill={halo} opacity={0.18} /> : null}
      <Path d={d} fill={fill} />
    </G>
  );
}

/** The centerpiece medal joining the loop: an upright oval with a raised rim. */
function Centerpiece({ x, y, fill, rim, halo }: { x: number; y: number; fill: string; rim: string; halo?: string }) {
  return (
    <G>
      {halo ? <Ellipse cx={x} cy={y} rx={MEDAL_RX + 5} ry={MEDAL_RY + 5} fill={halo} opacity={0.18} /> : null}
      <Ellipse cx={x} cy={y} rx={MEDAL_RX} ry={MEDAL_RY} fill={fill} />
      <Ellipse cx={x} cy={y} rx={MEDAL_RX - 3} ry={MEDAL_RY - 3} fill="none" stroke={rim} strokeWidth={1} opacity={0.6} />
      <Circle cx={x - MEDAL_RX * 0.35} cy={y - MEDAL_RY * 0.4} r={2} fill="#FFFFFF" opacity={0.6} />
    </G>
  );
}
