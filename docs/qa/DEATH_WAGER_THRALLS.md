# Death Wager · Bone Thrall crossings

16 December 2026 · [Native Godot run and GUT](https://github.com/zampolit73/Misdeal/actions/runs/49717766917) · [Replay driver and workflow](https://github.com/zampolit73/Misdeal/tree/18d3b9e7c8a51887919d03aea303c3ea250f3b7b) · [66 paired comparisons](wager_thrall_crossings.csv)

## Observed problem

The [guard pass](DEATH_WAGER_GUARD.md) left eight affected samples at 60 Hz. Replaying the same 54 fixtures with a mask comparison on every live tick reproduced all eight on the earlier sampling grid and found 27 additional ticks. In seven of the eight original samples the main blocker was the Crypt Guard. The other involved the two Bone Thralls converging on the Knight.

Shift the two approach cues from (−10, ±54) to (−4, ±60) in the Death Wager presentation stage. Increase the final pair clearance radii for two thralls to (78, 100) and for a guard and a thrall to (80, 112). Existing limits on steps, reach and recoil still apply. Collision, target selection, damage, order logic, authored frames and the ordinary F6 control remain unchanged.

## Every-tick comparison

| Fixed Hz | Pairs | Live ticks per version | Affected before | Affected after | Longest run before → after |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 30 | 6 | 3,332 | 6 | 2 | 1 → 1 |
| 60 | 54 | 47,950 | 35 | 1 | 5 → 1 |
| 120 | 6 | 13,857 | 34 | 1 | 13 → 1 |

At 60 Hz, Assault improved from two affected ticks to zero, Hunt from ten to zero and Staged from 23 to one. On the prior every-third-tick grid, the same 60 Hz comparison is eight to one. The number of affected ticks fell in 16 pairs and remained unchanged in 50. All four remaining ticks across the three rates involve a Bone Thrall. No other living actor lost half its silhouette on these inputs.

The single remaining tick at 60 Hz is Knight/Mage with Staged. Its peak rose from 51.0% to 71.5% even as the count fell from three ticks to one. On the 30 Hz Ranger-led pack a single tick still reaches 87.3%. The highest 120 Hz rate of cover left on one tick was 51.2% for Ranger/Knight/Jack. The largest per-tick draw movement at 120 Hz rose from 12.62 to 18.31 px during a contact in this last case. These are residual review points for movement quality.

## Verification

- All 66 paired battles matched on starting units, combat trace, outcome, elapsed time, first hit, first target damaged by the party, hit counts, incoming HP loss, gold, debt and Last Deal state. Traces include positions, HP, target, survival, hit stop, attack interval, attack cooldown and support cooldown. The matching event hashes represent 15,361 attack, damage, healing and sound requests per version across the three rates. Use comparisons within each frequency.
- Jack's displayed bite step follows the projected target. While both Jack and the guard were alive, his displayed point differed by up to 12.37 px at 60 Hz. His simulation coordinates matched. At 60 Hz his peak estimated coverage stayed below 50%. The greatest projected separation at a recorded thrall attack went from 98.00 to 98.87 px at 60 Hz. This is a measurement after draw easing and reactions.
- The new isolated test holds simulation positions fixed and checks room beside the guard after 12 layout steps. The parent gave 70.04 px and failed the 79–82 px range. The change passed all 13 focused tests with 283 assertions.
- The workflow repeats 15 of the 60 Hz pairs with the native renderer and verifies the reward options after the upgraded Mage and Ranger win. The native comparisons duplicate local cases and are excluded from the count of 66.
- The full GUT run passed 549 tests across 101 scripts with 113,963 assertions. The 26 warnings consist of 25 float/integer comparisons and one test cleanup warning, matching the previous run.

## How to reproduce

Use the campaign scene with Godot 4.7.2, seed 713, fresh profiles and the [same parties and orders](DEATH_WAGER_GUARD.md) as the previous pass. Restore only the stage from parent 2c88cca for the control. Set DENSE=yes to sample every live tick. Local headless runs omit image capture and stop at the result screen. Use the linked workflow for the native subset on Linux, Xvfb, GL Compatibility, 1280×720 and dummy audio. The hound_trio / staged and hound_order / hunt recordings capture 240 consecutive frames each per version. CI artifacts expire after 14 days.

Estimate cover on the current sprite alpha masks in draw order, step two pixels and alpha ≥ 0.5. Count a tick once when at least half of any living actor is hidden by other living actors. Ignore scenery, labels, transient effects and fallen actors. The CSV records the prior grid in third_before and third_after, hidden mask sample totals in cover_before and cover_after and the largest displayed step in pixels in step_before and step_after. Attack gap columns use 60 Hz only. Tests cover prepared encounters at one seed. Windows playback and human playtesting remain unverified.
