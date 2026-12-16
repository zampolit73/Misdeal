# Southern Road · Twin archers V17

F6 only. Open `res://scenes/dev/act2_marks_v17.tscn`. Both enemies use the same unit resource. The draw stage binds each by spawn slot and keeps the two lanes through retreat, damage, pursuit and death. Compare the three-person party on both maps and the solo Knight. The approved campaign scenes stay unchanged.

## Provenance

The [V8 forest](https://github.com/zampolit73/Misdeal/tree/192f8618377e2071b2218bbee9e185b6cbaa2a33/docs/qa/arena_scale_pass/v8) is copied byte for byte. The original [V14 test pack](../v14/README.md) supplies White Dust V6 and the same damage feedback on both sides. Checksums are registered in THIRD_PARTY_ASSETS.json. No new external art. The clearing treatment is a static material applied to Pine Marks only. It preserves the upper bark marks, textures and HUD.

## Paired replay · 2026-12-16

[Code](https://github.com/zampolit73/Misdeal/commit/af68090999f4356b8b88a90977109a91148677db) · [Actions](https://github.com/zampolit73/Misdeal/actions/runs/49881635806) · [Native frames and clips](https://github.com/zampolit73/Misdeal/actions/runs/49881635806/artifacts/17039541082) (7-day retention). Archive digest `sha256:57fbf00f234f1fcce6b6287425f859410c908be2a9fa575af0e885c1bc421e70`.

Godot 4.7.2 on Linux. Seed 283, formation 0. Nine party orders per encounter (three trios, three pairs and three solos) at each fixed rate. All 31771 tick snapshots matched in 54 headless replay pairs. Snapshots include position, HP, alive status, targets and hits by slot, cooldown, action, facing, combat clocks and completion. Slot IDs distinguish shooters sharing one resource. This exercise covers two encounters with a fixed seed.

| Hz | Room | Both alive | Archer overlap | HP on other archer | Name on other archer | Shield vs archer | Hero vs hero |
|---:|---|---:|---:|---:|---:|---:|---:|
| 30 | Pine Marks | 1121 | 248 → 0 | 126 → 0 | 216 → 0 | 0 → 0 | 430 → 0 |
| 30 | White Dust | 1948 | 955 → 0 | 556 → 0 | 1032 → 0 | 0 → 0 | 865 → 0 |
| 60 | Pine Marks | 2222 | 486 → 0 | 249 → 0 | 421 → 0 | 0 → 0 | 846 → 0 |
| 60 | White Dust | 3861 | 1882 → 0 | 1116 → 0 | 2047 → 0 | 0 → 0 | 1691 → 0 |
| 120 | Pine Marks | 4420 | 964 → 0 | 488 → 0 | 839 → 0 | 0 → 0 | 1688 → 0 |
| 120 | White Dust | 7690 | 3960 → 0 | 2695 → 0 | 4489 → 0 | 0 → 0 | 3269 → 0 |

Each arrow compares the earlier proposal with V17 at the same rate. Each column counts actor pairs per tick, using transformed sprite texels at alpha ≥ 0.5. HP tests include a 14 px extension on the left. Label tests use control rectangles against the other archer's silhouette. These counts exclude opposing teams, spell effects and floating numbers. Timesteps are correlated, so compare within each row. See [30 Hz](trace-30.log), [60 Hz](trace-60.log) and [120 Hz](trace-120.log). The headless runner also launches and exits each card from the V15, V16 and V17 review menus.

## Native review

Full party at 60 Hz with [1280×720](1280/capture.log) and [960×540](960/capture.log) OpenGL compatibility windows. Four 1280×720 lossless clips of the first five seconds, 150 frames each. Compare Pine Marks at tick 138 and White Dust at tick 228. File checksums cover [48 stills](frames.sha256) and [4 clips](clips.sha256). To verify [decoded frames](motion.sha256), decode each MKV to contiguous rgb24, preserving frame order, with the same base name and a .rgb extension. No Windows or hardware GPU test.

Keep the art and presentation choices separate from campaign integration. On review, watch the Knight close the last step against the shield and follow the two identical opponents across retreats.

## Follow-up

The [first run](https://github.com/zampolit73/Misdeal/actions/runs/49879819326) still counted one allied collision at 30 Hz and one at 120 Hz for Knight and Mage in White Dust. Rotating the two visual contact offsets around the shield from (±52, −62) to (±48, −65) kept their length within 0.2 px and cleared both. All measured same-team overlap columns reached zero in the second run. This does not certify arbitrary seeds or every HUD placement.

[Development inventory](inventory.log) registered 932 of 932 changed resources with zero errors. Eight legacy documentation and baseline review warnings remain outside this comparison.
