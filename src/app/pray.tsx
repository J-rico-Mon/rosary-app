import * as Haptics from 'expo-haptics';
import { useKeepAwake } from 'expo-keep-awake';
import { router, useLocalSearchParams } from 'expo-router';
import { useSQLiteContext } from 'expo-sqlite';
import { useEffect, useMemo, useRef, useState, type ComponentRef } from 'react';
import { ActivityIndicator, Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';

import { Button } from '@/components/button';
import { RosaryStrand, STRAND_THICKNESS } from '@/components/rosary-strand';
import { fill, getContentPack } from '@/content';
import { MYSTERY_SETS, type MysterySetId } from '@/content/types';
import { Fonts, MaxContentWidth, Spacing } from '@/constants/theme';
import {
  DEFAULT_SETTINGS,
  finishSession,
  getSession,
  loadSettings,
  saveProgress,
  startSession,
  type Session,
  type Settings,
} from '@/db/database';
import { beadPosition, buildRosary, clampStep, type Step } from '@/engine/rosary';
import { useTheme } from '@/hooks/use-theme';

const pack = getContentPack('en');
const ui = pack.ui;

function isSet(value: unknown): value is MysterySetId {
  return typeof value === 'string' && (MYSTERY_SETS as string[]).includes(value);
}

export default function PrayScreen() {
  useKeepAwake();
  const c = useTheme();
  const db = useSQLiteContext();
  const params = useLocalSearchParams<{ set?: string; session?: string }>();

  const [session, setSession] = useState<Session | null>(null);
  const [index, setIndex] = useState(0);
  const [finished, setFinished] = useState(false);
  const [settings, setSettings] = useState<Settings>(DEFAULT_SETTINGS);
  const scrollRef = useRef<ComponentRef<typeof ScrollView>>(null);

  // Load the session to resume, or start a new one.
  useEffect(() => {
    let active = true;
    (async () => {
      const existing = params.session ? await getSession(db, params.session) : null;
      const s = existing ?? (await startSession(db, isSet(params.set) ? params.set : 'joyful'));
      if (!active) return;
      setSession(s);
      setIndex(clampStep(s.last_step, buildRosary(s.mystery_set)));
    })();
    return () => {
      active = false;
    };
  }, [db, params.session, params.set]);

  useEffect(() => {
    loadSettings(db).then(setSettings).catch(() => {});
  }, [db]);

  const steps = useMemo(() => (session ? buildRosary(session.mystery_set) : []), [session]);

  if (!session || steps.length === 0) {
    return (
      <SafeAreaView style={[styles.safe, styles.center]}>
        <ActivityIndicator color={c.accent} />
      </SafeAreaView>
    );
  }

  const set = pack.mysteries[session.mystery_set];
  const step = steps[index];
  const isLast = index === steps.length - 1;
  const beads = beadPosition(step);

  const goTo = (next: number) => {
    setIndex(next);
    scrollRef.current?.scrollTo({ y: 0, animated: false });
    saveProgress(db, session.id, next).catch(() => {});
  };

  const onNext = async () => {
    Haptics.selectionAsync().catch(() => {});
    if (isLast) {
      await finishSession(db, session.id, index);
      Haptics.notificationAsync(Haptics.NotificationFeedbackType.Success).catch(() => {});
      setFinished(true);
      return;
    }
    goTo(index + 1);
  };

  const onBack = () => index > 0 && goTo(index - 1);
  const close = () => (router.canGoBack() ? router.back() : router.replace('/'));

  if (finished) {
    return (
      <SafeAreaView style={[styles.safe, styles.center, { padding: Spacing.four }]}>
        <View style={[styles.content, { alignItems: 'center', gap: Spacing.three }]}>
          <Text style={[styles.completeTitle, { color: c.text }]}>{ui.complete}</Text>
          <Text style={[styles.body, { color: c.textSecondary, textAlign: 'center' }]}>{ui.completeBody}</Text>
          <Button label={ui.done} onPress={close} style={{ alignSelf: 'stretch', marginTop: Spacing.four }} />
        </View>
      </SafeAreaView>
    );
  }

  return (
    <SafeAreaView style={styles.safe}>
      {/* Top bar */}
      <View style={[styles.top, styles.content]}>
        <Pressable onPress={close} accessibilityRole="button" accessibilityLabel="Close" hitSlop={12}>
          <Text style={[styles.close, { color: c.textSecondary }]}>✕</Text>
        </Pressable>
        <Text style={[styles.setName, { color: c.textSecondary }]}>{set.title}</Text>
        <Text style={[styles.count, { color: c.textSecondary }]}>
          {index + 1}/{steps.length}
        </Text>
      </View>
      <View style={[styles.track, styles.content, { backgroundColor: c.backgroundElement }]}>
        <View
          style={[styles.fill, { backgroundColor: c.accent, width: `${((index + 1) / steps.length) * 100}%` }]}
        />
      </View>

      {settings.beadPosition === 'top' ? (
        <>
          <View style={[styles.strandTop, styles.content]}>
            {beads ? <RosaryStrand position={beads} orientation="horizontal" /> : null}
          </View>
          <ScrollView ref={scrollRef} style={styles.flex} contentContainerStyle={styles.scroll}>
            <View style={styles.content}>
              <StepView step={step} />
            </View>
          </ScrollView>
        </>
      ) : (
        <View style={[styles.flex, styles.row, styles.content]}>
          <View style={styles.strandLeft}>
            {beads ? <RosaryStrand position={beads} orientation="vertical" /> : null}
          </View>
          <ScrollView ref={scrollRef} style={styles.flex} contentContainerStyle={styles.scrollBeside}>
            <StepView step={step} />
          </ScrollView>
        </View>
      )}

      <View style={[styles.bottom, styles.content]}>
        <Button label={ui.back} variant="secondary" onPress={onBack} disabled={index === 0} style={styles.back} />
        <Button label={isLast ? ui.finish : ui.next} onPress={onNext} style={styles.flex} />
      </View>
    </SafeAreaView>
  );
}

function StepView({ step }: { step: Step }) {
  const c = useTheme();

  if (step.kind === 'mystery') {
    const mystery = pack.mysteries[step.set].mysteries[step.decade];
    const setWord = pack.mysteries[step.set].title.replace(' Mysteries', '');
    return (
      <View style={styles.stepGap}>
        <Text style={[styles.eyebrow, { color: c.textSecondary }]}>
          {fill(ui.decade, { n: step.decade + 1 })}
        </Text>
        <Text style={[styles.eyebrow, { color: c.accent }]}>
          {`${ui.ordinals[step.decade]} ${setWord} Mystery`}
        </Text>
        <Text style={[styles.title, { color: c.text }]}>{mystery.title}</Text>
        <Text style={[styles.meta, { color: c.textSecondary }]}>
          {ui.fruit}: {mystery.fruit}
        </Text>
        <View style={[styles.quote, { borderColor: c.border }]}>
          <Text style={[styles.scripture, { color: c.text }]}>{mystery.scripture.text}</Text>
          <Text style={[styles.meta, { color: c.textSecondary }]}>{mystery.scripture.ref}</Text>
        </View>
        <Text style={[styles.body, { color: c.text }]}>{mystery.reflection}</Text>
      </View>
    );
  }

  const prayer = pack.prayers[step.prayer];
  let eyebrow = '';
  let beads: { count: number; current: number } | null = null;

  if (step.section === 'decade' && step.decade !== undefined) {
    eyebrow = fill(ui.decade, { n: step.decade + 1 });
    if (step.bead) beads = { count: 10, current: step.bead };
  } else if (step.section === 'intro' && step.bead) {
    eyebrow = ui.introIntentions[step.bead - 1];
    beads = { count: 3, current: step.bead };
  }

  return (
    <View style={styles.stepGap}>
      {eyebrow ? <Text style={[styles.eyebrow, { color: c.textSecondary }]}>{eyebrow}</Text> : null}
      <Text style={[styles.title, { color: c.text }]}>
        {prayer.title}
        {beads ? (
          <Text style={[styles.titleCount, { color: c.textSecondary }]}>
            {'  '}
            {fill(beads.count === 10 ? ui.ofTen : ui.ofThree, { n: beads.current })}
          </Text>
        ) : null}
      </Text>
      <Text style={[styles.prayer, { color: c.text }]}>{prayer.text}</Text>
    </View>
  );
}

const styles = StyleSheet.create({
  safe: { flex: 1 },
  center: { alignItems: 'center', justifyContent: 'center' },
  flex: { flex: 1 },
  content: { width: '100%', maxWidth: MaxContentWidth, alignSelf: 'center' },
  top: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    paddingHorizontal: Spacing.four,
    paddingTop: Spacing.two,
    paddingBottom: Spacing.three,
  },
  close: { fontSize: 20, width: 40 },
  setName: { fontSize: 15, fontWeight: '500' },
  count: { fontSize: 15, width: 40, textAlign: 'right', fontVariant: ['tabular-nums'] },
  track: { height: 3, borderRadius: 2, overflow: 'hidden', width: 'auto', marginHorizontal: Spacing.four },
  fill: { height: 3 },
  scroll: { flexGrow: 1, padding: Spacing.four, paddingTop: Spacing.three },
  scrollBeside: { flexGrow: 1, paddingRight: Spacing.four, paddingLeft: Spacing.two, paddingVertical: Spacing.four },
  row: { flexDirection: 'row' },
  strandTop: { height: STRAND_THICKNESS, alignItems: 'center', justifyContent: 'center', marginTop: Spacing.four },
  strandLeft: { width: STRAND_THICKNESS + Spacing.three, alignItems: 'flex-end', paddingTop: Spacing.four },
  stepGap: { gap: Spacing.three },
  eyebrow: { fontSize: 13, letterSpacing: 0.6, textTransform: 'uppercase' },
  title: { fontSize: 28, fontFamily: Fonts.serif },
  titleCount: { fontSize: 17, fontFamily: Fonts.sans },
  prayer: { fontSize: 22, lineHeight: 34, fontFamily: Fonts.serif },
  scripture: { fontSize: 19, lineHeight: 29, fontFamily: Fonts.serif, fontStyle: 'italic' },
  quote: { borderLeftWidth: 2, paddingLeft: Spacing.three, gap: Spacing.two },
  meta: { fontSize: 15 },
  body: { fontSize: 17, lineHeight: 26 },
  completeTitle: { fontSize: 32, fontFamily: Fonts.serif },
  bottom: {
    flexDirection: 'row',
    gap: Spacing.two,
    paddingHorizontal: Spacing.four,
    paddingTop: Spacing.two,
    paddingBottom: Spacing.three,
  },
  back: { minWidth: 100 },
});
