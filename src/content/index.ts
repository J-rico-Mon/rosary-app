import enMysteries from './en/mysteries.json';
import enPrayers from './en/prayers.json';
import enUi from './en/ui.json';
import type { ContentPack } from './types';

const en: ContentPack = {
  language: 'en',
  prayers: enPrayers,
  mysteries: enMysteries,
  ui: enUi,
};

// Filipino ('fil') is added in Phase 1 as a second folder with the same three files.
const packs: Record<string, ContentPack> = { en };

export function getContentPack(language: string = 'en'): ContentPack {
  return packs[language] ?? en;
}

/** Replace {name} placeholders in a UI string. */
export function fill(template: string, values: Record<string, string | number>): string {
  return template.replace(/\{(\w+)\}/g, (_, key: string) => String(values[key] ?? ''));
}
