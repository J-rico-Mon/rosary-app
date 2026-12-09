import { router, useFocusEffect } from 'expo-router';
import { useSQLiteContext } from 'expo-sqlite';
import { useCallback, useMemo, useState } from 'react';
import { Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';

import { Button } from '@/components/button';
import { fill, getContentPack } from '@/content';
import { MYSTERY_SETS, type MysterySetId } from '@/content/types';
import { Fonts, MaxContentWidth, Spacing } from '@/constants/theme';
import { discardSession, getUnfinishedSession, type Session } from '@/db/database';
import { mysteriesForDate } from '@/engine/mysteries';
import { buildRosary } from '@/engine/rosary';
import { useTheme } from '@/hooks/use-theme';

const pack = getContentPack('en');
const ui = pack.ui;

export default function HomeScreen() {
  const c = useTheme();
  const db = useSQLiteContext();
  const today = useMemo(() => new Date(), []);
  const todays = useMemo(() => mysteriesForDate(today), [today]);
  const [selected, setSelected] = useState<MysterySetId>(todays.set);
  const [unfinished, setUnfinished] = useState<Session | null>(null);

  useFocusEffect(
    useCallback(() => {
      let active = true;
      getUnfinishedSession(db).then((s) => active && setUnfinished(s));
      return () => {
        active = false;
      };
    }, [db]),
  );

  const set = pack.mysteries[selected];
  const dateLabel = `${ui.weekdays[today.getDay()]}, ${today.toLocaleDateString(undefined, {
    month: 'long',
    day: 'numeric',
  })}`;
  const totalSteps = unfinished ? buildRosary(unfinished.mystery_set).length : 0;

  const start = () => router.push({ pathname: '/pray', params: { set: selected } });
  const resume = () => unfinished && router.push({ pathname: '/pray', params: { session: unfinished.id } });
  const startOver = async () => {
    if (!unfinished) return;
    await discardSession(db, unfinished.id);
    setUnfinished(null);
  };

  return (
    <SafeAreaView style={styles.safe}>
      <ScrollView contentContainerStyle={styles.scroll}>
        <View style={styles.content}>
          <View style={styles.header}>
            <Text style={[styles.date, { color: c.textSecondary }]}>{dateLabel}</Text>
            <Pressable
              onPress={() => router.push('/settings')}
              accessibilityRole="button"
              accessibilityLabel={ui.settings}
              hitSlop={12}>
              <Text style={[styles.settingsLink, { color: c.accent }]}>{ui.settings}</Text>
            </Pressable>
          </View>
          <Text style={[styles.appName, { color: c.text }]}>{ui.appName}</Text>

          {unfinished && (
            <View style={[styles.card, { backgroundColor: c.backgroundElement }]}>
              <Text style={[styles.cardLabel, { color: c.textSecondary }]}>
                {pack.mysteries[unfinished.mystery_set].title}
              </Text>
              <Text style={[styles.cardBody, { color: c.text }]}>
                {fill(ui.resumeHint, { step: unfinished.last_step + 1, total: totalSteps })}
              </Text>
              <View style={styles.row}>
                <Button label={ui.resume} onPress={resume} style={styles.flex} />
                <Button label={ui.startOver} variant="quiet" onPress={startOver} />
              </View>
            </View>
          )}

          <View style={[styles.card, { borderColor: c.border, borderWidth: StyleSheet.hairlineWidth }]}>
            <Text style={[styles.cardLabel, { color: c.textSecondary }]}>
              {selected === todays.set ? ui.todaysMysteries : ui.pickAnother}
              {selected === todays.set && todays.season
                ? ` · ${fill(ui.seasonNote, { season: ui.seasons[todays.season] })}`
                : ''}
            </Text>
            <Text style={[styles.setTitle, { color: c.text }]}>{set.title}</Text>
            {set.mysteries.map((m, i) => (
              <Text key={m.title} style={[styles.mystery, { color: c.text }]}>
                <Text style={{ color: c.textSecondary }}>{i + 1}. </Text>
                {m.title}
              </Text>
            ))}
          </View>

          <View style={styles.chips}>
            {MYSTERY_SETS.map((id) => {
              const isOn = id === selected;
              return (
                <Pressable
                  key={id}
                  accessibilityRole="button"
                  accessibilityState={{ selected: isOn }}
                  onPress={() => setSelected(id)}
                  style={[styles.chip, { backgroundColor: isOn ? c.backgroundSelected : c.backgroundElement }]}>
                  <Text style={[styles.chipText, { color: isOn ? c.text : c.textSecondary }]}>
                    {pack.mysteries[id].title.replace(' Mysteries', '')}
                  </Text>
                </Pressable>
              );
            })}
          </View>

          <Button label={ui.start} onPress={start} />
        </View>
      </ScrollView>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  safe: { flex: 1 },
  scroll: { flexGrow: 1, alignItems: 'center', padding: Spacing.four },
  content: { width: '100%', maxWidth: MaxContentWidth, gap: Spacing.four },
  header: { flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center', marginTop: Spacing.two },
  date: { fontSize: 15 },
  settingsLink: { fontSize: 15, fontWeight: '600' },
  appName: { fontSize: 34, fontFamily: Fonts.serif, marginTop: -Spacing.three },
  card: { borderRadius: 18, padding: Spacing.four, gap: Spacing.two },
  cardLabel: { fontSize: 13, letterSpacing: 0.6, textTransform: 'uppercase' },
  cardBody: { fontSize: 17 },
  setTitle: { fontSize: 24, fontFamily: Fonts.serif, marginBottom: Spacing.one },
  mystery: { fontSize: 17, lineHeight: 26 },
  row: { flexDirection: 'row', gap: Spacing.two, marginTop: Spacing.two },
  flex: { flex: 1 },
  chips: { flexDirection: 'row', flexWrap: 'wrap', gap: Spacing.two },
  chip: { paddingHorizontal: 14, paddingVertical: 9, borderRadius: 999 },
  chipText: { fontSize: 15, fontWeight: '500' },
});
