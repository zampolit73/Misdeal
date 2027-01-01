# Guard Kennels V2 · 2 January 2027 · visual review

Base `6d222484de1fcc946c236c3a2f2d6d0ca7391592`. In the QA hub open **F6 → Акт I → Бой → ПСАРНЯ · III · НОВАЯ КАРТА**. The registered scene uses the [selected courtyard B](../../COMBAT_DIVERSITY_5_2.md) and unchanged battle rules. This card remains outside the 46-card ordinary Act I pool. Historical static and living B review entries and the manual campaign trial keep their previous rendering. No change to the Armory branch.

The registered material reads the existing warning, its hound index and the actual launch count. The left gate belongs to hound 1 and the right gate to hound 2, regardless of formation or current position. The ring lifts through the order. A launch releases that chain once, shakes the bars locally and drops grit from the eaves. A cancelled order only relaxes the chain. Pausing and ending use the backdrop clock. Disabling motion shows the untouched B texture. The authored shader is recorded in `THIRD_PARTY_ASSETS.json`. No paint, actor, sound, RNG or save changes.

## Reproduce

Use the same copy of the review script on both imported checkouts. Run from each project root with Godot 4.7.2 and a fresh profile each time. Set DRIVER to the absolute path of the candidate's `scripts/dev/kennels_v2_review.gd`. The script refuses to overwrite an ordinary player profile.

```bash
output=$(mktemp -d)
mkdir -p "$output/profile"
XDG_DATA_HOME="$output/profile" "$GODOT" --path . --fixed-fps 60 \
  --windowed --resolution 1280x720 --rendering-method gl_compatibility \
  --audio-driver Dummy --write-movie "$output/full.avi" \
  --script "$DRIVER" -- "$output" 0 trio
```

For the alternate layout use 960×540, omit the movie option and pass `1 trio` for stills. For the headless matrix use `--headless --fixed-fps 60` in place of the window, renderer, audio and movie options. Pass layout 0 or 1 and party solo or trio. Compare the paired `combat.jsonl` files with `cmp`. Seed 713, Knight alone or with Ranger and Mage, assault at tick 105, normal combat speed. No scripted launches.

| Capture | Matched steps | Observation |
| --- | ---: | --- |
| Native GL 1280×720, layout 0, trio | 715 | Hound 1 warns, launches and hits at 153, 252, 286. Hound 2 at 398, 504, 509. |
| Native GL 960×540, layout 1, trio | 736 | Hound 1 launches twice. All ten matched PNGs have identical RGB from row 225 through 539. |
| Headless 0, solo and trio | 852 and 715 | Identical traces through victory. |
| Headless 1, solo and trio | 857 and 736 | Identical traces through victory. |

The two native runs used Mesa software GL on Linux. The trace compares live state, actor positions, target indices, animation state, HP, cooldowns, special and regular damage, order counters and path endpoints. The review movie `Misdeal_Kennels_V2_AB.mp4` starts with the same 7.6 seconds at 1× in each version. At 15.2 s and 20 s, paired close views at 0.5× show the first launch and the handler's second order.

## Local checks

- Living arenas GUT passed all 12 tests and 22,889 assertions, including cancellation, pause, one release, motion toggle and finish. The suite still reports unrelated Act II card lookup and Bone Shepherd idle warnings.
- Historical courtyard audit passed 692 headless checks across eight pairs. The registered trial completed all 12 phases and 353 checks including win, loss, restore and retry.
- DEV asset inventory passed with 2,571 registered paths and zero errors or warnings. No release or ordinary campaign acceptance is claimed.
