# [DECISIONS.md](http://DECISIONS.md)

## A) Questions I'd have asked

- Eligibility window: does `recorded_at` or `submitted_at` gate whether an
entry counts for a challenge that's closed? (Feed has cases where they
disagree.) **Assumed:** `recorded_at` — the athlete's effort is what
should count, not upload lag. All timestamps are parsed with their
stated offsets and compared as **absolute UTC instants** (not string
compare, not "challenge offset" arithmetic).
- Distance / unit validation: how close must `(distance, distance_unit)`
be to `target_distance_m`? **Assumed:** convert to meters, then accept
within **±2%** of `target_distance_m` (e.g. ±60 m on a 3 km challenge).
Entries outside that band are ineligible, not ranked.
- `category: null` athletes: excluded from every category filter, but do
they still qualify for an implicit "all categories" view? **Assumed:**
yes, "All" shows everyone; a specific category shows only matching
athletes.
- Non-member entry in a `membership_required` challenge marked `verified`
(feed has this): is that a data bug or something the UI should surface?
**Assumed:** surface it as a flagged/excluded result, don't silently rank
it — a real backend should never let this happen, so I treat it as
suspicious rather than trustworthy.
- Duplicate `source_activity_id` across two different athletes: same
question — **assumed** this is a fraud signal, excluded from ranking and
logged, not just first-one-wins.
- No spec for tie-breaking on exact ties. **Assumed:** earlier `recorded_at`
wins; documented as a guess, not a confirmed rule.
- Who is "the current user" for pending submissions on the leaderboard?
**Assumed:** synthetic athlete `ath_local` ("You") — not present in the
fixture. Pending / locally verified rows merge onto the leaderboard as
that athlete only.
- After a stub upload succeeds, the entry is not written into
`challenge_feed.json` (read-only fixture). Should it disappear from the
UI? **Assumed:** keep it and **merge it into the ranked leaderboard** as a
normal `ath_local` row (with a real rank, no special “local verified”
badge). Pending / in-flight submissions still appear above the board with
a pending label until they resolve. Still never mutates the JSON asset.
- Multiple valid entries for the same athlete in one challenge: should each
appear as its own leaderboard row? **Assumed:** no — **best-per-athlete
only.** After eligibility filters, keep a single result per athlete using
`rank_direction` (lowest time for `asc`, highest reps for `desc`; ties
break on earlier `recorded_at`). The same rule applies to multiple
locally verified `ath_local` submissions: only the best one is merged
onto the leaderboard (pending/in-flight rows can still show separately
until they resolve).



## B) Architecture

Two features (`leaderboard`, `entry_submission`), each with its own
`bloc / models / repository / ui` slice, sharing nothing but `core/`
(API stub, constants, shared widgets, pending-queue contract). Business
state lives entirely in BLoC; UI is stateless and dumb. Persistence is
split by lifetime: the `challenge_feed.json` fixture is read-only
"server" data loaded once at startup; the submission queue is the only
thing durably persisted to disk (Hive, behind a repository interface),
because it's the only thing that must survive a force-kill. The
leaderboard never mutates the fixture — it renders a merge of
fixture-verified entries and the current user's locally-queued /
locally-verified entries at read time.

## C) Trade-offs

- Chose local disk persistence (Hive, not in-memory) for the submission
queue at the cost of a small amount of I/O complexity — non-negotiable
given the force-kill requirement.
- Chose per-entry exponential backoff over a single global retry loop —
more code, but avoids one huge file starving every other queued upload.
- Chose a hard cap of 5 automatic retry attempts per entry, then require a
manual retry — protects against infinite silent retry loops, at the cost
of occasionally requiring the athlete to notice and tap "retry" once. Time
spent offline with zero connectivity doesn't count against the cap, only
attempts that actually reached (and failed against) the API.
- Chose to retain locally verified stub successes in the leaderboard merge
rather than dropping them after upload — better for demos against a
read-only fixture; would be unnecessary once a real backend returned the
verified entry in the feed.
- Persist demo "Simulate offline" / failure-rate toggles to Hive so a
force-kill or hot restart keeps the stub offline; the queue only drains
when offline is turned back off (or on cold start if already online).
Feed reads always serve the local fixture — offline/failure-rate only
affect `submitEntry`, so the leaderboard never becomes a dead-end error
screen when demo offline is left on.
- Skipped a generalized "rules engine" for eligibility filtering in favor of
five explicit, ordered, testable functions — less extensible, much easier
to read and verify against the fixture data in the time available.
- UI is prompt-scoped (Leaderboard + Submit Entry only), visually inspired
by Hardcore Harry screenshots — not a rebuild of Explore, multi-step
Strava wizard, or full bottom navigation.
- PendingEntry / SubmissionStatus live in `core/queue/` (with thin
re-exports under entry_submission/models) so leaderboard can merge the
queue without a cross-feature model import — a small deviation from the
rules file's folder sketch that follows the cross-feature sharing rule.



## D) Three things I deliberately did not build

1. **Real conflict resolution for the duplicate-activity-id case and member case** — I flag
  it, I don't adjudicate which entry is legitimate. That needs a human or a
   fraud-review workflow, not a client-side heuristic.
2. **A generic offline sync framework** — the queue is purpose-built for one
  entity (entries), not an abstracted sync engine for arbitrary data. Not  worth building for this task.
3. **Configurable retry/backoff parameters** — values are hardcoded
  constants, not user- or server-tunable. Fine for a stub; would need to be
   remote-configurable in production.



## E) What breaks first at 12,000 athletes

Client-side ranking of the full feed. The app loads every entry into memory
and re-runs the eligibility + best-per-athlete + sort pipeline whenever the
challenge or category changes. That is fine for a small fixture; at ~12k
athletes (and many more raw entries) it becomes slow, memory-heavy, and the
wrong place for the work. Production needs server-side ranking with
paginated top-N results — the client should only merge the current user's
pending/local rows onto a page of ranked results, not recompute the board.

## F) AI usage

Used Claude for initial plan and data analysis (models, bloc skeletons,
repository interfaces) and for spotting data-quality issues in the fixture
JSON (timezone mismatches, duplicate activity IDs, out-of-window entries). 
Then I generated the rules file, decisions file and the cursor prompt file.
I used Cursor IDE to implement the assignment and provided it the files from 
claude and screenshot references for UI. First I planned the execution in Plan
mode then I switched to Agent mode to implement the code.

Few places it was wrong / had to be corrected:   

1. Initially it showed verified submissions outside the leaderboard. So I updated this to merge the
  entry into the leaderboard if submission is successful. Only failed and pending submissions will  
    be shown above the leaderboard as pendin.
2. It implemented an offline screen which blocked the user from entering the app if device was
  offline. This is bad! Because it blocks the user from entering the app and there's not point in that!  
    How will the user submit entry in locations with bad or no connection offline. So removed that screen.
3. Others - bunch of UI/UX/logics edits and enhancements

