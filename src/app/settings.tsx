import { router } from 'expo-router';
import { useSQLiteContext } from 'expo-sqlite';
import { useEffect, useState } from 'react';
import { Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';

import { RosaryStrand } from '@/components/rosary-strand';
import { getContentPack } from '@/content';
import { Fonts, MaxContentWidth, Spacing } from '@/constants/theme';
import { DEFAULT_SETTINGS, loadSettings, saveSetting, type Settings } from '@/db/database';
import { INTRO_PIECES, type BeadPosition } from '@/engine/rosary';
import { useTheme } from '@/hooks/use-theme';

const ui = getContentPack('en').ui;

/** A sample strand for the previews: the introduction strand, on the second Hail Mary. */
const SAMPLE: BeadPosition = { strand: 'intro', pieces: INTRO_PIECES, current: 3, prayed: 3 };

export default function SettingsScreen() {
  const c = useTheme();
  const db = useSQLiteContext();
  const [settings, setSettings] = useState<Settings>(DEFAULT_SETTINGS);

  useEffect(() => {
    loadSettings(db).then(setSettings).catch(() => {});
  }, [db]);

  const choose = (beadPosition: Settings['beadPosition']) => {
    setSettings((s) => ({ ...s, beadPosition }));
    saveSetting(db, 'beadPosition', beadPosition).catch(() => {});
  };

  const close = () => (router.canGoBack() ? router.back() : router.replace('/'));

  return (
    <SafeAreaView style={styles.safe}>
      <View style={[styles.top, styles.content]}>
        <Pressable onPress={close} accessibilityRole="button" accessibilityLabel={ui.close} hitSlop={12}>
          <Text style={[styles.close, { color: c.textSecondary }]}>✕</Text>
        </Pressable>
      </View>
      <ScrollView contentContainerStyle={styles.scroll}>
        <View style={[styles.content, { gap: Spacing.three }]}>
          <Text style={[styles.title, { color: c.text }]}>{ui.settings}</Text>

          <Text style={[styles.section, { color: c.textSecondary }]}>{ui.beadPosition}</Text>
          <Text style={[styles.hint, { color: c.textSecondary }]}>{ui.beadPositionHint}</Text>

          <Option
            label={ui.beadTop}
            hint={ui.beadTopHint}
            selected={settings.beadPosition === 'top'}
            onPress={() => choose('top')}>
            <View style={styles.previewTop}>
              <RosaryStrand position={SAMPLE} orientation="horizontal" />
              <TextLines />
            </View>
          </Option>

          <Option
            label={ui.beadLeft}
            hint={ui.beadLeftHint}
            selected={settings.beadPosition === 'left'}
            onPress={() => choose('left')}>
            <View style={styles.previewLeft}>
              <RosaryStrand position={SAMPLE} orientation="vertical" />
              <View style={styles.flex}>
                <TextLines />
              </View>
            </View>
          </Option>
        </View>
      </ScrollView>
    </SafeAreaView>
  );
}

function Option({
  label,
  hint,
  selected,
  onPress,
  children,
}: {
  label: string;
  hint: string;
  selected: boolean;
  onPress: () => void;
  children: React.ReactNode;
}) {
  const c = useTheme();
  return (
    <Pressable
      onPress={onPress}
      accessibilityRole="radio"
      accessibilityState={{ selected }}
      accessibilityLabel={label}
      style={[
        styles.option,
        {
          borderColor: selected ? c.accent : c.border,
          borderWidth: selected ? 2 : StyleSheet.hairlineWidth,
          backgroundColor: c.background,
        },
      ]}>
      <View style={styles.optionHead}>
        <View style={[styles.radio, { borderColor: selected ? c.accent : c.border }]}>
          {selected ? <View style={[styles.radioDot, { backgroundColor: c.accent }]} /> : null}
        </View>
        <View style={styles.flex}>
          <Text style={[styles.optionLabel, { color: c.text }]}>{label}</Text>
          <Text style={[styles.hint, { color: c.textSecondary }]}>{hint}</Text>
        </View>
      </View>
      <View style={[styles.preview, { backgroundColor: c.backgroundElement }]}>{children}</View>
    </Pressable>
  );
}

/** Grey bars standing in for prayer text in the previews. */
function TextLines() {
  const c = useTheme();
  return (
    <View style={styles.lines}>
      {[0.9, 1, 0.75, 0.6].map((w, i) => (
        <View key={i} style={[styles.line, { width: `${w * 100}%`, backgroundColor: c.backgroundSelected }]} />
      ))}
    </View>
  );
}

const styles = StyleSheet.create({
  safe: { flex: 1 },
  flex: { flex: 1 },
  content: { width: '100%', maxWidth: MaxContentWidth, alignSelf: 'center' },
  top: { paddingHorizontal: Spacing.four, paddingTop: Spacing.two },
  close: { fontSize: 20, width: 40 },
  scroll: { padding: Spacing.four },
  title: { fontSize: 32, fontFamily: Fonts.serif, marginBottom: Spacing.two },
  section: { fontSize: 13, letterSpacing: 0.6, textTransform: 'uppercase', marginTop: Spacing.two },
  hint: { fontSize: 15, lineHeight: 21 },
  option: { borderRadius: 18, padding: Spacing.three, gap: Spacing.three },
  optionHead: { flexDirection: 'row', gap: Spacing.three, alignItems: 'center' },
  optionLabel: { fontSize: 17, fontWeight: '600' },
  radio: { width: 22, height: 22, borderRadius: 11, borderWidth: 2, alignItems: 'center', justifyContent: 'center' },
  radioDot: { width: 10, height: 10, borderRadius: 5 },
  preview: { borderRadius: 12, padding: Spacing.three },
  previewTop: { alignItems: 'center', gap: Spacing.two },
  previewLeft: { flexDirection: 'row', gap: Spacing.three, alignItems: 'flex-start' },
  lines: { alignSelf: 'stretch', gap: 8, paddingTop: Spacing.two },
  line: { height: 8, borderRadius: 4 },
});
