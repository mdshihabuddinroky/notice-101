# Notice 101

A small notice board on one screen. Unread notices stand out, tapping a notice opens it in place and marks it read, and a failed save rolls back with a Retry snackbar. English and Bangla, light and dark.

## How to run

Uses FVM with Flutter 3.47.8 (pinned in `.fvmrc`).

```bash
fvm flutter pub get
fvm dart run build_runner build --delete-conflicting-outputs
fvm flutter run
```

Everything is mock data. There are no API keys.

## How to see each state

- **Loading:** just open the app. The mock API waits 5 seconds before it answers, and the skeletons show the whole time.
- **Empty:** in `lib/features/notices/data/api/mock_notice_adapter.dart`, comment out this line inside `_notices`:
  `seed = await _readSeed();`
  Then restart the app. (The "You're all caught up" view is different: open the Unread filter after reading everything.)
- **Error:** turn the internet off and open the app, then turn it back on and tap Retry. Or open Settings (top bar) and switch on "Fail next load", then restart the app.
- **Save failed (rollback):** open Settings, switch on "fail next save", then tap a notice or Mark all read. The notice goes back to unread and a snackbar offers Retry. The switch turns itself off after one failure.

## Folder structure

```
lib/
  main.dart, bootstrap.dart      start up, providers, localisation
  app/                           router, app widget, DI (composition.dart), network config
  common/                        theme, colours, spacing, motion, haptics, l10n helper
  widgets/common/                small shared widgets (chips, buttons, skeleton, state panel)
  features/notices/
    data/                        api (Dio + mock adapter), models, repository impl, local read-state store
    domain/                      entities, repository interface, failures
    presentation/                pages, widgets, riverpod providers
assets/mock/notices.json         the 12 seed notices
assets/translations/             en.json, bn.json
test/                            unit and widget tests
```

## Key decisions

- **Load 5 s, save 0.5 s.** The brief says both: the list answers after 5 seconds, the saves after about half a second. They are two separate delays in the mock adapter.
- **Real connection check.** The mock is local, so turning the internet off would change nothing. The adapter tries a real TCP connect to 1.1.1.1 and 8.8.8.8 first and fails like a network error if both fail. That is what makes the "internet off" error state work.
- **Dates added.** The brief gave only times (like `09:45:00`) and only 5 of the 12 notices. I wrote the other 7 myself and put a full date on each notice, so the list can be sorted. The mock shifts the dates so the newest one is always about 2 hours old.
- **Rollback only touches the changed ids.** If a save fails, only the notices that save changed go back. A notice you changed later, or a fresh fetch that landed meanwhile, is left alone.
- **Repository provider overridden at bootstrap.** `composition.dart` builds the Dio client, mock adapter and repository and overrides `noticeRepositoryProvider`. Screens only see the domain interface, so they never import the data layer.
- **Saves run one at a time.** The screen changes at once, saves go through a queue, and asking for a state the notice already has is ignored. That is also the double-tap guard.
- **Read state** is kept in memory inside the mock API and also saved with shared_preferences, so it survives a restart.

## Flutter version

The brief asks for the latest stable Flutter. I used 3.47.8 because that was the version already installed through FVM. It is not the newest stable (3.50.2). I chose not to download another SDK.

## What I cut / with more time

- The attachment chip only shows. Tapping it does nothing, because I did not add a link opener (no url_launcher).
- The mock API is fully local, so there is no real network code path beyond the Dio adapter.
- With more time: open the attachment link, widget tests for more edge cases (rotation, large text), a proper integration test of the rollback flow, and paging for long lists.
- Checked on an iPhone 18 Pro simulator (iOS 27). Not run on Android or a real device. The error state was checked with the debug switch, not by cutting the internet.

## Screenshots

| Screen | File |
| --- | --- |
| Notices | <img src="docs/screenshots/notices.png" width="220" alt="notices"> |
| Notice opened | <img src="docs/screenshots/opened.png" width="220" alt="opened"> |
| Save failed | <img src="docs/screenshots/save_failed.png" width="220" alt="save_failed"> |
| Loading | <img src="docs/screenshots/loading.png" width="220" alt="loading"> |
| Empty | <img src="docs/screenshots/empty.png" width="220" alt="empty"> |
| Error | <img src="docs/screenshots/error.png" width="220" alt="error"> |
| All caught up | <img src="docs/screenshots/caught_up.png" width="220" alt="caught_up"> |
| Dark mode | <img src="docs/screenshots/dark.png" width="220" alt="dark"> |
| Bangla | <img src="docs/screenshots/bangla.png" width="220" alt="bangla"> |

Screen recording (23 s): [docs/recording.mp4](docs/recording.mp4)

## Tests and analysis

`flutter analyze` is clean, code is formatted, and all 52 tests pass (`fvm flutter test`).

## AI usage log

I used Claude Code to plan, write, review and test this app. My prompts are listed one by one in [docs/PROMPTS.md](docs/PROMPTS.md).
