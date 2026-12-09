/**
 * Calm and minimal: warm paper tones in light mode, deep night tones in dark mode,
 * one quiet blue accent.
 */

import { Platform } from 'react-native';

export const Colors = {
  light: {
    text: '#1F1D1A',
    textSecondary: '#6B665F',
    background: '#FAF8F4',
    backgroundElement: '#F0ECE5',
    backgroundSelected: '#E4DED3',
    border: '#E2DCD2',
    accent: '#3E5C76',
    accentText: '#FFFFFF',
    beadEmpty: '#D9D2C6',
  },
  dark: {
    text: '#F2EFE9',
    textSecondary: '#A39E96',
    background: '#121212',
    backgroundElement: '#1D1C1A',
    backgroundSelected: '#2A2926',
    border: '#2E2C29',
    accent: '#8FB0CC',
    accentText: '#0E1A24',
    beadEmpty: '#3A3834',
  },
} as const;

export type ThemeColors = (typeof Colors)['light'] | (typeof Colors)['dark'];

export const Fonts = Platform.select({
  ios: { sans: 'system-ui', serif: 'ui-serif' },
  default: { sans: 'normal', serif: 'serif' },
  web: { sans: 'system-ui, sans-serif', serif: 'Georgia, serif' },
});

export const Spacing = {
  one: 4,
  two: 8,
  three: 16,
  four: 24,
  five: 32,
  six: 64,
} as const;

export const MaxContentWidth = 640;
