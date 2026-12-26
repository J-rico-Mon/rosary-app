# Rosary App

A calm, minimal rosary app for iOS and Android, built with Flutter.

**Status: Phase 0, Foundations (Flutter port).** A full rosary can be prayed in guided text mode, fully offline, and it resumes where you stopped. Screens follow the Round 1 design: Home, Choose mysteries, Prayer session and Rosary complete, plus simple Prayers and Settings tabs.

## First-time setup

You need the [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.27 or newer).

This repo holds the app code but not the generated iOS and Android project folders. Create them once, in this folder:

```bash
flutter create . --platforms=android,ios --org com.jecocreates --project-name rosary_app
flutter pub get
```

`flutter create .` only adds the missing native folders; it does not overwrite `lib/`, `test/` or `pubspec.yaml`. Commit the new `android/` and `ios/` folders after that.

## Run it on your phone

```bash
flutter devices        # check your phone or simulator is listed
flutter run            # build and launch
```

- **Android:** turn on Developer options and USB debugging, plug in the phone, then `flutter run`.
- **iPhone:** needs a Mac with Xcode. Open `ios/Runner.xcworkspace` once to pick your signing team, then `flutter run`.

## Commands

| Command | What it does |
| --- | --- |
| `flutter run` | Build and launch on a connected device |
| `flutter test` | Run the prayer engine tests |
| `flutter analyze` | Lint and type-check |
| `dart format .` | Format the code |

## Project layout

```
lib/
  main.dart           App shell and the four tabs
  engine/             Prayer engine: rosary steps, mysteries by day, liturgical seasons
  content/            Loads the content packs below
  data/               Saves your place, prayed days and settings on the device
  state/              App state shared by the screens
  theme/              Colors and type from the design
  widgets/            Buttons, rows, rosary icon, bead strand, week dots
  screens/            Home, Mysteries, Prayer session, Complete, Prayers, Me
assets/content/
  en/, fil/           prayers.json, mysteries.json, ui.json
assets/fonts/         Cormorant Garamond and DM Sans, with their licenses
test/                 Engine and content tests
```

## How it works

- `engine/rosary.dart` turns the rosary into a flat list of 79 steps (74 without the Fatima Prayer). Every view reads this list.
- `engine/mysteries.dart` picks the mysteries by weekday. On Sundays of Advent and Christmas it picks the Joyful mysteries; on Sundays of Lent, the Sorrowful.
- `data/progress.dart` saves your place after every step, so a rosary interrupted by a call resumes exactly there. It also keeps the days you prayed for the streak.
- **Daily reminder** (Settings › Daily reminder): `engine/reminder_plan.dart` works out the next 30 reminder times in local time, and `data/reminders.dart` schedules each one with that day's mysteries in the text. The app tops up the 30 days every time it opens. If the app isn't opened for a month, reminders stop until it is.
- **Light and dark mode** (Settings › Appearance: Automatic, Light, Dark): `theme/app_theme.dart` holds both palettes from the design. Automatic follows the phone.

## Content

The app ships in English (`en`) and Filipino (`fil`). On first launch it follows the phone's language; people can switch in Settings › Language.

- Prayers: traditional English wording, and the traditional Tagalog prayers (Ama Namin, Aba Ginoong Maria, Sumasampalataya, Aba Po Santa Mariang Hari).
- Scripture (English): Douay-Rheims (Challoner revision), public domain.
- Scripture (Filipino): **working translation. Replace with an approved Tagalog Bible text (and its license or permission) before launch.**
- Reflections: written for this app in both languages. **Draft: needs review by a priest or catechist before launch.**
- Filipino UI copy: **first draft, needs review by a native speaker.**

## Updating prayers and text without an app update

The app checks this repo for newer content every time it opens, downloads it in the background, keeps it on the phone for offline use, and switches to it right away.

To publish a change:

1. On GitHub, edit the file you want under `assets/content/` on the `flutter` branch (for example `fil/prayers.json`).
2. In `assets/content/manifest.json`, raise `"version"` by 1.
3. Commit. Phones pick it up the next time the app opens (GitHub can take up to about 5 minutes to serve the new files).

Safety rules built into the app:

- A file that doesn't parse, or is missing a prayer, a mystery or a UI key, is ignored and the phone keeps what it has. The tests run the same checks, so run `flutter test` after big edits.
- `"schema"` is for changes that need new app code. Leave it at 1 unless the app is updated to read a new format; phones with an older app ignore content with a higher schema.
- When a new app release ships newer content than the phone downloaded, the built-in content wins.
- This works while the repo is public. If it becomes private, move `assets/content/` somewhere public and change `contentBaseUrl` in `lib/data/content_updates.dart`.

## Adding a language

Copy `assets/content/en/` to a new folder, translate the three files, add the folder under `assets:` in `pubspec.yaml`, and add the code and name to `supportedLanguages` in `lib/content/content.dart`. The tests check that every prayer, mystery and UI key is present.

## Fonts

Cormorant Garamond and DM Sans are bundled in `assets/fonts/` (weights 400 to 700, with italics), so the app shows the right type offline from the first launch. Both fonts are under the SIL Open Font License; the license texts are in `assets/fonts/`.
