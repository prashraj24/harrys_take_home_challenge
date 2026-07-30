# Harry's Challenges

Flutter take-home: leaderboard + offline entry submission against a stub API.

## Run

```bash
flutter pub get
flutter run
```

## Test

```bash
flutter test
```

## Demo tips

On **Submit Entry**, use the debug panel to toggle:

- **Simulate offline** — queue waits; attempts are not consumed
- **Simulate 50% failure rate** — online failures count toward the 5-attempt cap, then manual Retry

Fixture data: `lib/source_data/challenge_feed.json` (read-only).
