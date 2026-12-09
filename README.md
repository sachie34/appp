# GymBench (`gym_bench`)

An offline-ready Android workout and drill reference application built with **Flutter**, **Dart (Material 3)**, **Provider**, and **Hive**. GymBench transforms public JSONPlaceholder posts into structured workout drill reference cards that remain browsable and bookmarkable even in zero-signal gyms or after a full force-close and reopen with no internet connection.

---

## Features

- **Full Drill Catalog (100 Drills):** Fetches all records from `GET https://jsonplaceholder.typicode.com/posts` with a 10-second timeout and maps every record into a validated `Drill` reference card.
- **Offline-First Hive Persistence:** Automatically caches the complete raw JSON payload and ISO-8601 `savedAt` timestamp in Hive so drills survive app restarts and offline sessions.
- **Search & Routine Track Filtering:** Instant search across drill title, training notes, and `#ID`, paired with horizontal `FilterChip` selectors for `All` and `Routine Track 1`–`10`.
- **Pull-to-Refresh & Clear State Handling:** Supports `RefreshIndicator` reloads, dedicated loading spinner state, empty-cache error state with a working **Retry** button, and an **Offline** banner displaying the last sync timestamp.
- **Saved Routine & Display Settings:** Bookmark drills from the list or detail view into Hive (`saved_routine`), toggle **Compact cards** density (`settings`), or clear cached API data with a confirmation dialog.

---

## Tech Stack

| Layer | Package / Tool | Version |
|---|---|---|
| Framework | Flutter (Material 3) | `>=3.19.0` |
| Language | Dart (Null-Safe) | `>=3.3.0 <4.0.0` |
| Networking | `http` | `^1.2.2` |
| State Management | `provider` (`ChangeNotifier`) | `^6.1.2` |
| Local Storage | `hive` + `hive_flutter` | `^2.2.3` / `^1.1.0` |
| Testing & Linting | `flutter_test` + `flutter_lints` | SDK / `^5.0.0` |

---

## Data Mapping (`GET https://jsonplaceholder.typicode.com/posts`)

All records returned by the endpoint are parsed and displayed (no `.take(30)` truncation).

| API Field | GymBench Field | Display Format |
|---|---|---|
| `id` (`1`–`100`) | Drill Number | `Drill #1` – `Drill #100` |
| `userId` (`1`–`10`) | Routine Track | `Routine Track 1` – `Routine Track 10` |
| `title` | Drill Name | Card & detail headline |
| `body` | Training Notes | Preview on card / full text on detail screen |

---

## Hive Boxes

All three boxes are initialized via `Hive.initFlutter()` and opened in `main()` before `runApp()`:

| Box Name | Key | Stored Value | Purpose |
|---|---|---|---|
| `drills_cache` | `'latest_posts'` | `Map` with `rawJson` (`String`) & `savedAt` (`String`, ISO-8601) | Offline fallback payload and last-sync timestamp |
| `saved_routine` | `<int>` (Drill ID) | `true` (`bool`) | Persisted user-bookmarked drills |
| `settings` | `'compactMode'` | `bool` | Persisted compact card layout preference |

---

## Setup, Run, Test & Build Commands

See [`docs/ANDROID_SETUP.md`](docs/ANDROID_SETUP.md) for full Android SDK and `edu.dyci` setup details.

```bash
# 1. Generate Android runner directory (if android/ is not yet present)
flutter create --platforms=android --org edu.dyci .

# 2. Ensure AndroidManifest.xml (main) includes INTERNET permission
powershell -ExecutionPolicy Bypass -File .\scripts\ensure_android_internet.ps1

# 3. Install dependencies
flutter pub get

# 4. Run static analysis
flutter analyze

# 5. Run unit and repository tests
flutter test

# 6. Run on a connected Android device or emulator
flutter run

# 7. Build release APK
flutter build apk --release
```

---

## Verification & Acceptance Status

| Check / Deliverable | Status |
|---|---|
| Source code (`lib/`), unit tests (`test/`), scripts & docs committed | Completed |
| `flutter pub get` / `flutter analyze` / `flutter test` execution | **NOT TESTED / PENDING** (run locally with Flutter SDK) |
| Android device / emulator run (`flutter run`) | **NOT TESTED / PENDING** |
| Offline airplane-mode acceptance test | **NOT TESTED / PENDING** |
| Real device screenshots (`screenshots/*.png`) | **NOT TESTED / PENDING** |
| Release APK build (`flutter build apk --release`) | **NOT TESTED / PENDING** |

### Offline Acceptance Test Steps

1. Launch GymBench with an active internet connection and wait for all 100 drills to load.
2. Bookmark 2–3 drills and toggle **Compact cards** in **Saved & Settings**.
3. Enable **Airplane Mode** (disable Wi-Fi and Mobile Data) on the Android device/emulator.
4. **Force-close** GymBench from Android Recents / App Info.
5. Reopen GymBench while still offline:
   - Confirm the **Offline** banner appears at the top with the last-sync timestamp.
   - Confirm all 100 cached drills, search, Routine Track filters, detail screens, saved bookmarks, and compact mode work normally.
6. Disable Airplane Mode and **pull-to-refresh** on the Drills list; confirm the cache updates and the Offline banner disappears.

---

## Team & Work Allocation

| Member Name | Role | Assigned Modules |
|---|---|---|
| `[Member 1 Name]` | Data & Offline Persistence | `lib/models/drill.dart`, `lib/services/drill_repository.dart`, Hive cache setup |
| `[Member 2 Name]` | State Management & UI Screens | `lib/providers/drill_provider.dart`, `lib/screens/*`, `lib/widgets/*`, `lib/main.dart` |
| `[Member 3 Name]` | QA Testing, Android Config & Docs | `test/*`, `scripts/ensure_android_internet.ps1`, `docs/ANDROID_SETUP.md`, `README.md` |

---

## Limitations

- **Read-Only Placeholder Dataset:** Drill titles and training notes come from JSONPlaceholder `/posts` (Latin placeholder text) and cannot be edited or created in-app.
- **Local-Only Persistence:** Bookmarks (`saved_routine`) and settings are stored locally on the device via Hive; there is no user authentication, cloud sync, or multi-device backup.
- **Manual Refresh Only:** The app fetches updates on launch or pull-to-refresh without background sync workers.

---

## Screenshots

Capture the following six screenshots from the real running Android app and save them in `/screenshots` (see [`screenshots/README.md`](screenshots/README.md)):

| Screen / State | File Path |
|---|---|
| Drills Catalog (Online) | `screenshots/list.png` |
| Drill Detail View | `screenshots/detail.png` |
| Saved Routine & Settings | `screenshots/saved.png` |
| Offline Mode Banner & Cached List | `screenshots/offline.png` |
| Loading State | `screenshots/loading.png` |
| Empty-Cache Error State | `screenshots/error.png` |
