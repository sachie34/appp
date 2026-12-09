# App Screenshots

All screenshot assets referenced in the root `README.md` must be captured directly from the **real running `gym_bench` Android app** on an emulator or physical device—do not use mockups, wireframes, or synthetic images.

## Required Files

1. **`list.png`** — Main `Drills` screen loaded online showing the search bar, Routine Track filter chips (`All`, `Track 1`–`Track 10`), and drill reference cards.
2. **`detail.png`** — `DrillDetailScreen` displaying the Drill Number badge, Routine Track badge, title, Training Notes card, and `Save to Routine` / `Remove from Routine` button.
3. **`saved.png`** — `Saved & Settings` screen showing the `Compact cards` switch, `Clear Cached API Data` action, and bookmarked drills under `Saved Routine`.
4. **`offline.png`** — `Drills` screen after enabling Airplane Mode and force-closing/reopening the app, showing the `OfflineBanner` with the last-sync timestamp above cached drill cards.
5. **`loading.png`** — Initial loading spinner (`CircularProgressIndicator` + `"Loading workout drills..."`) while fetching from JSONPlaceholder.
6. **`error.png`** — Empty-cache error state (`"Could Not Load Drills"` + working `Retry` button) when launching offline with no cached payload.
