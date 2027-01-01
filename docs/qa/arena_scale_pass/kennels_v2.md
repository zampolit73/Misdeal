# Guard Kennels · 2 January 2027 · dust only

Use **F6 → Акт I → Бой → ПСАРНЯ · III · НОВАЯ КАРТА**. The owner rejected the added ironwork in `c933a7b6`. The [selected courtyard B](../../COMBAT_DIVERSITY_5_2.md) at `6d222484` is the visual baseline. Keep the old lantern, banner, gate textures and floor. The card remains outside the ordinary 46-card Act I pool.

Only an actual lunge starts the short fall of loose dust under the corresponding eave. The launch counter and hound index come from the existing controller. The warning and its cancellation produce no effect. The material uses the pausable backdrop clock. Turning off motion restores the static B plate and clears the effect. The original shader is registered in `THIRD_PARTY_ASSETS.json`.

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

Omit the movie option for PNGs at phase changes and 16, 28 and 56 ticks after each launch. Use 960×540 and `1 trio` for the other formation. For the headless matrix use `--headless --fixed-fps 60` in place of the window, renderer, audio and movie options. Pass layout 0 or 1 and party solo or trio. Compare the paired `combat.jsonl` files with `cmp`. Seed 713, Knight alone or with Ranger and Mage, assault at tick 105, normal combat speed. No scripted launches.

| Capture | Matched steps | Observation |
| --- | ---: | --- |
| Native GL 1280×720, layout 0, trio | 715 | Hound 1 warns, launches and hits at 153, 252, 286. Hound 2 at 398, 504, 509. |
| Native GL 960×540, layout 1, trio | 736 | Hound 1 launches twice. Both bursts stay under the left eave. |
| Headless 0, solo and trio | 852 and 715 | Identical traces through victory. |
| Headless 1, solo and trio | 857 and 736 | Identical traces through victory. |

The native runs used Mesa software GL on Linux. Both sizes produced 16 matched PNG pairs against the original courtyard. In each set seven were pixel-identical. In the other nine all changed pixels were confined to falling dust under the eaves. At 1280×720 differences stayed in rows 166–276. At 960×540 they stayed in rows 124–207. The JSONL comparisons include positions, targets, animation state, HP, cooldowns, damage, order counters and path endpoints.

The review movie `Misdeal_Kennels_Dust_AB.mp4` opens with both launches at normal speed. At 7.6 and 11.4 seconds, synchronized close-ups compare the rejected version on the left and the dust-only version on the right at 0.5×. Their 715-step traces also match.

## Local checks

- Living arenas GUT passed 12 tests and 22,889 assertions. Coverage includes warning, cancellation, single launch, pause, motion toggle and finish. The suite also reports existing Act II card and Bone Shepherd idle warnings.
- Native registered F6 slot 4, variant 1 passed 50 checks from the table through a solo victory and reward back to the table.
- DEV inventory passed for 2,571 registered paths with zero warnings and errors. This is a preview and does not change distribution status.
