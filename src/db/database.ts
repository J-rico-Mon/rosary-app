import type { SQLiteDatabase } from 'expo-sqlite';

import type { MysterySetId } from '@/content/types';

export const DATABASE_NAME = 'rosary.db';
const SCHEMA_VERSION = 1;

/** Runs before the app renders. Each schema change gets its own numbered block. */
export async function migrateDbIfNeeded(db: SQLiteDatabase): Promise<void> {
  const row = await db.getFirstAsync<{ user_version: number }>('PRAGMA user_version');
  let version = row?.user_version ?? 0;
  if (version >= SCHEMA_VERSION) return;

  if (version === 0) {
    await db.execAsync(`
      PRAGMA journal_mode = WAL;
      CREATE TABLE IF NOT EXISTS sessions (
        id TEXT PRIMARY KEY NOT NULL,
        devotion_id TEXT NOT NULL,
        mystery_set TEXT NOT NULL,
        started_at TEXT NOT NULL,
        finished_at TEXT,
        last_step INTEGER NOT NULL DEFAULT 0,
        mode TEXT NOT NULL DEFAULT 'text',
        updated_at TEXT NOT NULL,
        deleted INTEGER NOT NULL DEFAULT 0
      );
      CREATE INDEX IF NOT EXISTS sessions_started ON sessions (started_at);
      CREATE TABLE IF NOT EXISTS settings (
        key TEXT PRIMARY KEY NOT NULL,
        value TEXT NOT NULL,
        updated_at TEXT NOT NULL
      );
    `);
    version = 1;
  }

  await db.execAsync(`PRAGMA user_version = ${version}`);
}

export type Session = {
  id: string;
  devotion_id: string;
  mystery_set: MysterySetId;
  started_at: string;
  finished_at: string | null;
  last_step: number;
  mode: string;
};

const now = () => new Date().toISOString();

function newId(): string {
  return `${Date.now().toString(36)}-${Math.random().toString(36).slice(2, 10)}`;
}

export async function startSession(db: SQLiteDatabase, set: MysterySetId): Promise<Session> {
  const session: Session = {
    id: newId(),
    devotion_id: 'rosary',
    mystery_set: set,
    started_at: now(),
    finished_at: null,
    last_step: 0,
    mode: 'text',
  };
  await db.runAsync(
    `INSERT INTO sessions (id, devotion_id, mystery_set, started_at, last_step, mode, updated_at)
     VALUES (?, ?, ?, ?, ?, ?, ?)`,
    session.id,
    session.devotion_id,
    session.mystery_set,
    session.started_at,
    0,
    session.mode,
    session.started_at,
  );
  return session;
}

export function getSession(db: SQLiteDatabase, id: string): Promise<Session | null> {
  return db.getFirstAsync<Session>('SELECT * FROM sessions WHERE id = ? AND deleted = 0', id);
}

/** The most recent rosary that was started but not finished. */
export function getUnfinishedSession(db: SQLiteDatabase): Promise<Session | null> {
  return db.getFirstAsync<Session>(
    `SELECT * FROM sessions
     WHERE finished_at IS NULL AND deleted = 0
     ORDER BY updated_at DESC LIMIT 1`,
  );
}

export async function saveProgress(db: SQLiteDatabase, id: string, step: number): Promise<void> {
  await db.runAsync('UPDATE sessions SET last_step = ?, updated_at = ? WHERE id = ?', step, now(), id);
}

export async function finishSession(db: SQLiteDatabase, id: string, step: number): Promise<void> {
  const t = now();
  await db.runAsync(
    'UPDATE sessions SET last_step = ?, finished_at = ?, updated_at = ? WHERE id = ?',
    step,
    t,
    t,
    id,
  );
}

/** Soft delete, so the change can sync later. */
export async function discardSession(db: SQLiteDatabase, id: string): Promise<void> {
  await db.runAsync('UPDATE sessions SET deleted = 1, updated_at = ? WHERE id = ?', now(), id);
}

// ---- Settings (key/value) ----

export type Settings = {
  beadPosition: 'top' | 'left';
};

export const DEFAULT_SETTINGS: Settings = { beadPosition: 'top' };

export async function loadSettings(db: SQLiteDatabase): Promise<Settings> {
  const rows = await db.getAllAsync<{ key: string; value: string }>('SELECT key, value FROM settings');
  const stored = Object.fromEntries(rows.map((r) => [r.key, r.value]));
  return {
    beadPosition: stored.beadPosition === 'left' ? 'left' : DEFAULT_SETTINGS.beadPosition,
  };
}

export async function saveSetting<K extends keyof Settings>(
  db: SQLiteDatabase,
  key: K,
  value: Settings[K],
): Promise<void> {
  await db.runAsync(
    `INSERT INTO settings (key, value, updated_at) VALUES (?, ?, ?)
     ON CONFLICT(key) DO UPDATE SET value = excluded.value, updated_at = excluded.updated_at`,
    key,
    String(value),
    now(),
  );
}
