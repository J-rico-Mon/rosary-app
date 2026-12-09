import { Pressable, StyleSheet, Text, type PressableProps } from 'react-native';

import { useTheme } from '@/hooks/use-theme';

type Props = PressableProps & {
  label: string;
  variant?: 'primary' | 'secondary' | 'quiet';
};

export function Button({ label, variant = 'primary', style, disabled, ...rest }: Props) {
  const c = useTheme();
  const bg = variant === 'primary' ? c.accent : variant === 'secondary' ? c.backgroundElement : 'transparent';
  const fg = variant === 'primary' ? c.accentText : variant === 'secondary' ? c.text : c.textSecondary;

  return (
    <Pressable
      accessibilityRole="button"
      accessibilityLabel={label}
      disabled={disabled}
      style={(state) => [
        styles.base,
        { backgroundColor: bg, opacity: disabled ? 0.4 : state.pressed ? 0.75 : 1 },
        typeof style === 'function' ? style(state) : style,
      ]}
      {...rest}>
      <Text style={[styles.label, { color: fg }]}>{label}</Text>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  base: {
    minHeight: 52,
    paddingHorizontal: 20,
    borderRadius: 14,
    alignItems: 'center',
    justifyContent: 'center',
  },
  label: { fontSize: 17, fontWeight: '600' },
});
