---
name: Harrys Challenges App
overview: Build a prompt-scoped Flutter app (Leaderboard + Submit Entry) with a stub API, pure eligibility/ranking pipeline, and a durable offline submission queue—styled after the Hardcore Harry dark UI refs without rebuilding Explore or multi-step Strava flows.
todos:
  - id: core-api-models
    content: "Core: .cursorrules, constants, FakeApiClient, fixture models, load challenge_feed.json"
    status: pending
  - id: eligibility-pipeline
    content: Pure eligibility/ranking pipeline + unit tests against fixture edge cases
    status: pending
  - id: leaderboard-feature
    content: Leaderboard repository merge, BLoC, dark UI (switcher, filters, podium/list, integrity)
    status: pending
  - id: submission-queue
    content: Hive pending queue, processor/backoff, submission BLoC + form + debug toggles
    status: pending
  - id: wire-and-docs
    content: App wiring, ath_local merge, DECISIONS.md updates, remaining queue tests
    status: pending
isProject: false
---

# Harry's Challenges — Implementation Plan

## Locked decisions

- Current user: synthetic athlete `ath_local` ("You") — never in fixture verified data.
- UI scope: **two screens only** (Leaderboard, Submit Entry), dark theme / components inspired by [`ui_reference_images/`](ui_reference_images/) (podium + list, blue CTAs, status badges). No Explore hub, bottom nav of 5 tabs, drum picker wizard, Strava-link step, or terms screen.
- [`DECISIONS.md`](DECISIONS.md) stays as-is for eligibility/category/membership/dupes/ties, with these additions documented there during build:
  - Timestamps compared as **UTC instants**.
  - Distance tolerance **±2%** of `target_distance_m`.
  - After stub success, local entry stays in leaderboard merge as **verified (local)** for `ath_local` (still never mutates [`lib/data/challenge_feed.json`](lib/data/challenge_feed.json)).
- Persistence: **Hive** behind a repository interface (survives force-kill; easy to swap).
- Rules file: copy [`cursor_rules.txt`](cursor_rules.txt) → `.cursorrules` so Cursor picks it up automatically.

## Architecture

```mermaid
flowchart LR
  UI[UI Screens] --> Bloc[flutter_bloc]
  Bloc --> LBRepo[LeaderboardRepository]
  Bloc --> SubRepo[EntrySubmissionRepository]
  LBRepo --> Api[FakeApiClient]
  SubRepo --> Api
  SubRepo --> Queue[Hive PendingQueue]
  LBRepo --> Queue
  Api --> Fixture[challenge_feed.json]
```

- Folder layout exactly as [`cursor_rules.txt`](cursor_rules.txt) Rule 1 (`core/` + `features/leaderboard` + `features/entry_submission`).
- Cross-feature rule: both repos depend on a shared **pending-queue contract in `core/`** (stream of `PendingEntry`), never bloc→bloc or feature→feature model imports.
- DI: construct `FakeApiClient`, queue store, repos, and provide blocs at app root in [`lib/main.dart`](lib/main.dart).

## Phase 1 — Core + fixture

- Move/confirm asset: load [`lib/data/challenge_feed.json`](lib/data/challenge_feed.json) via `rootBundle` (register in `pubspec.yaml`).
- `core/api/api_client.dart` + `fake_api_client.dart`:
  - `fetchFeed()`, `submitEntry(...)`
  - Mutable `isOffline` / `failureRate` for debug toggles
  - Artificial delay; offline → throw typed offline error (does **not** consume attempts); random failure when online consumes an attempt
- Models: `Challenge`, `Athlete`, `Entry` (+ enums for status, metric, rank direction) with `fromJson` / equality / `copyWith`.
- Constants: `app_strings`, `app_colors` (black / charcoal / primary blue from refs), `app_dimens`, `app_durations` (backoff: 2→4→8→16→32 capped 60s; queue poll interval).
- Shared widgets: `PrimaryButton`, `StatusBadge`.

## Phase 2 — Leaderboard (pipeline first, then BLoC/UI)

Pure functions under `features/leaderboard/` (unit-tested), applied in order:

1. Status = `verified` only  
2. Time window on **`recorded_at`** vs `opens_at`/`closes_at` (UTC instants)  
3. Membership: if `membership_required` and `!athlete.member` → integrity issue, not ranked  
4. Unit normalize → seconds or reps; distance → meters; reject outside ±2% of `target_distance_m` when distance applies  
5. Best-per-athlete by `rank_direction`  
6. Rank + tie-break earlier `recorded_at`  
7. Detect duplicate `source_activity_id` across different athletes → integrity list, exclude from ranks  

`LeaderboardRepository.getLeaderboard(challengeId, category)`:

- Load fixture via API  
- Run pipeline  
- Merge `ath_local` pending/local-verified rows from queue stream (pending visually distinct)  
- Return `LeaderboardRow`s + integrity findings  

BLoC events: challenge selected, category filter changed, refresh. States: loading / loaded / error.

UI ([`leaderboard_screen.dart`](lib/features/leaderboard/ui/leaderboard_screen.dart) + widgets):

- Challenge switcher (`chal_clock_the_3` / `chal_press_under_pressure`)
- Category chips: All / Open Male / Open Female / Masters 40+ (hide Masters when challenge has no that category)
- Optional compact top-3 podium when ≥3 rows; list tiles with rank, name, metric badge
- Integrity strip/badge (dup activity IDs, membership conflicts)
- Pending `ath_local` row styling via `StatusBadge`
- CTA → navigate to Submit for selected challenge

## Phase 3 — Entry submission + durable queue

Models: `PendingEntry`, `SubmissionStatus` (`queued` | `uploading` | `failed` | `verified`).

Flow (exact prompt spec):

1. On submit → build `PendingEntry` (`attemptCount: 0`, `queued`) → **Hive write first** → then UI feedback  
2. Queue processor: on app start, connectivity restore (toggle offline→online), and periodic timer while pending  
3. Per-entry exponential backoff from `attemptCount`; max **5** online failures → `failed` + manual Retry  
4. Offline does not increment `attemptCount`  
5. Relaunch rehydrates Hive before processing  

UI: challenge-aware value field (time mm:ss or reps), proof via `file_picker` (path only), status banner, debug switches wired to `FakeApiClient.isOffline` / `failureRate`.

## Phase 4 — Wiring, tests, DECISIONS

- App shell: dark `ThemeData`, routes between the two screens.
- Unit tests (high value only): eligibility pipeline edge cases from fixture (out-of-window Sarah, flagged Andy, retracted Cam, dup Strava ID Nikki/Lou, membership Andy on Press, unit conversion Brad minutes/miles); queue backoff / offline-vs-failed / 5-attempt cap.
- Update [`DECISIONS.md`](DECISIONS.md) section (a)/(f) with UTC, ±2%, local-verified merge, and one concrete AI correction once seen.
- Incremental commits per phase (when you ask to commit).

## Key packages

`flutter_bloc`, `equatable`, `hive` + `hive_flutter`, `file_picker`, `bloc_test` / `flutter_test` (dev).

## Out of scope (flag, do not build)

Auth, real network/Strava/Garmin, camera/video compression, Explore/multi-step wizard pixel-perfect parity, coverage-only widget tests.