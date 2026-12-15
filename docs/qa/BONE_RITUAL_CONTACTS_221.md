# Combat 2.2.1 · Bone Ritual contact spacing

2026-12-15 · [18 paired replays](bone_ritual_contacts_221.csv) · [Godot recordings and traces](https://github.com/zampolit73/Misdeal/actions/runs/49546543912) · [Original F6 preview and measurement method](BONE_RITUAL_COMBAT_22.md)

## Scope

Open `scenes/dev/qa_hub.tscn` with F6. Search for `combat22` to play the updated preview. F9 repeats and F10 returns. Searching for `bone_ritual` also lists the ordinary card. The ordinary card is the campaign presentation, **not** version 2.2 of the preview. F5 still has no RitualStage. The new preview uses the approved Ritual V3 sheets. The combat rules, timing and resources did not change.

- Raiders approach the nearer shoulder based on their displayed side. Neighbours allow room for a committed step. A separate check on the drawn feet keeps allies apart when their paths cross during a simultaneous approach.
- Jack takes a short step only when the projected distance warrants it. The contour uses the same point and depth as the visible pet. The default offset is zero.
- The F6 driver adds Knight + Ranger (`line`), Ranger + Mage (`scouts`), defense and staged plans. The replay timeout increases to 7,500 ticks because the defensive trio takes 3,248. No in-game duration changes.

## Verify in motion

| Replay and tick | Observation |
| --- | --- |
| trio-hunt 551 | The two lower raiders pass each other without hiding most of a sprite. |
| duo-hunt 337, 450 | Raider to Mage 109.9 → 88.0 px. Raider to Knight 105.0 → 81.3 px. |
| pack-assault 536, 607 | Both bites shorten from 105.9 to 80.3 px. Check the return step and contour. |
| knight-hunt 297 and line-hunt 421, 573 | Additional crossing checks when the frontline changes sides. These are headless checks only. |

## Results with the same V3 art

The baseline is the F6 pilot at `ad9d28d9`. These numbers cover the original eight cases plus ten more. The prior 2.2 report used an earlier art revision and a different comparison.

| Metric | F6 2.2 | F6 2.2.1 |
| --- | ---: | ---: |
| Covered silhouette samples | 1,745,136 / 101,523,663 | 1,428,498 / 101,522,455 |
| Pooled share | 1.72% | 1.41% |
| Actor-frames at least half hidden | 14 | 0 |
| Worst single-actor coverage | 82.76% | 48.07% |
| Melee openings over 100 px | 10 / 434 | 0 / 434 |
| Largest distance | 118.53 px | 88.02 px |

All 18 cases matched the previous preview and regular card on 18,786 state hashes and 3,969 events, including target, damage, healing and sound requests. Eight wins and ten losses matched. This evidence is limited to the selected cases and seed 713. Distances use rounded displayed actor origins at attack start. They do not measure painted contact. Sampled visibility excludes labels, magic and fallen units.

For each CSV case, run the Linux command from the original report with its team and plan. Use the same expanded driver on both checkouts. For each melee attack by a Knight, raider, Sentinel or Jack, use the two numeric actor suffixes to index `RITUAL_VIEW[tick-1]` and compute Euclidean distance between the first two coordinates. The campaign control uses `main`, and both previews use `live`.

The [capture branch](https://github.com/zampolit73/Misdeal/tree/a92480ff7bb2bee1770275c7bf8d8ffa674f95c0) records the previous preview and the first contact correction. Both Linux jobs passed and all 26 checksums verified. Three pairs were captured at 1280 × 720 and 60 fps. The other five pairs used headless Godot. After the additional ally crossing check was added, the final implementation matched the recorded candidate on all eight traces, including every rounded display coordinate and alive flag. The visual comparison uses synchronized half-speed crops and separately captured game audio from matching replays. No Windows playthrough or campaign approval.

The three previously failed workflows on `3dee25b7` passed on retry without code changes. The QA route checker now allows the audio thread 200 ms to release its final UI playback after restoring the original profile. This pause is limited to the headless test.

Final Linux checks on Godot 4.7.2 passed 536/536 GUT tests (113,671 assertions, 25 warnings), 469/469 Act I route checks and 1,551/1,551 full route checks. Neither settled route check reported leaked audio objects. The full run still logs two existing headless compiler errors in the unrelated Act II Burning Hay material. Development inventory passed with 920 registered paths and eight legacy warnings. The first local cold import exited 134 after import and the second completed normally. Both native jobs passed.
