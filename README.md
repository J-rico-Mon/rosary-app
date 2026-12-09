# Rosary App

A calm, minimal rosary app for iOS and Android, built with Expo (SDK 58) and React Native.

**Status: Phase 0, Foundations.** A full rosary can be prayed in guided text mode, fully offline, and it resumes where you stopped.

## Run it on your phone

1. Install the Expo Go app on your phone and update it to the latest version.
2. On your computer, in this folder:

   ```bash
   npm install
   npx expo start
   ```

3. Scan the QR code: with the Camera app on iPhone, or from inside Expo Go on Android. Your phone and computer must be on the same Wi-Fi.
   If they can't see each other, run `npx expo start --tunnel` instead.

## Scripts

| Command | What it does |
| --- | --- |
| `npm start` | Start the dev server |
| `npm test` | Run the prayer engine tests |
| `npm run typecheck` | Check TypeScript |
| `npm run lint` | Lint |

## Project layout

```
src/
  app/            Screens (Expo Router): index = Home, pray = Pray
  components/     Button, BeadRow
  content/        Content packs, one folder per language
    en/           prayers.json, mysteries.json, ui.json
  db/             SQLite schema and session storage
  engine/         Prayer engine: rosary steps, mysteries by day, liturgical seasons
  constants/      Colors, fonts, spacing
```

## How it works

- `engine/rosary.ts` turns the rosary into a flat list of 79 steps (74 without the Fatima Prayer). Every view reads this list.
- `engine/mysteries.ts` picks the mysteries by weekday. On Sundays of Advent and Christmas it picks the Joyful mysteries; on Sundays of Lent, the Sorrowful.
- `db/database.ts` saves your place after every step, so a rosary interrupted by a call resumes exactly there.

## Content

- Prayers: traditional English wording.
- Scripture: Douay-Rheims (Challoner revision), public domain.
- Reflections: written for this app. **Draft: needs review by a priest or catechist before launch.**

## Adding a language

Copy `src/content/en/` to a new folder (for example `fil/`), translate the three files, and register it in `src/content/index.ts`.
