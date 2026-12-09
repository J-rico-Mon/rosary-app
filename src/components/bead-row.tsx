import { StyleSheet, View } from 'react-native';

import { useTheme } from '@/hooks/use-theme';

/** A row of beads: those before `current` are prayed, `current` is highlighted. */
export function BeadRow({ count, current }: { count: number; current: number }) {
  const c = useTheme();
  return (
    <View style={styles.row} accessibilityLabel={`Bead ${current} of ${count}`}>
      {Array.from({ length: count }, (_, i) => {
        const n = i + 1;
        const done = n < current;
        const active = n === current;
        return (
          <View
            key={n}
            style={[
              styles.bead,
              {
                backgroundColor: done || active ? c.accent : c.beadEmpty,
                opacity: done ? 0.45 : 1,
                transform: [{ scale: active ? 1.3 : 1 }],
              },
            ]}
          />
        );
      })}
    </View>
  );
}

const styles = StyleSheet.create({
  row: { flexDirection: 'row', justifyContent: 'center', alignItems: 'center', gap: 12, height: 36 },
  bead: { width: 18, height: 18, borderRadius: 9 },
});
