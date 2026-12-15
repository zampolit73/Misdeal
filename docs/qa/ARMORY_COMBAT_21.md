# Combat 2.1 · Cursed Armory in the campaign

2026-12-15 · [Native replays](https://github.com/zampolit73/Misdeal/actions/runs/49504209611) · [Eight matched fixtures](armory_combat_21.csv) · [Earlier rule experiment](https://github.com/zampolit73/Misdeal/blob/6f5257f1d99df13c79efa2c517057fcce2a18dd8/docs/qa/ARMORY_COMBAT_2.md)

## Campaign change

Only the registered Cursed Armory scene opts into the presentation. The existing encounter owns movement, target selection, the 110° footprint, the 1.1 s warning, the 1.6 s recovery with 25% extra damage taken and all rewards. No Armorer link, interruption, special loadout or demo controls are active. No new assets, dependencies or save fields were introduced.

The stage projects the floor and submits visual transforms before drawing. The actors retain their simulation positions. The same floor projection draws the clipped warning sector at foot height. Visual steps, recoil, captions and contact effects follow the actors. Jack's contour can sample projected blockers. Its default transformation in other fights is the identity.

The battle saves its reward immediately. The final enemy can finish falling for 0.70 s while the simulation stays frozen. The first click, touch or accept input reveals the result without opening the reward. A second action can claim it. Loss and checkpoint recovery bypass the delay.

## What was measured

[Control a8fa49d7](https://github.com/zampolit73/Misdeal/commit/a8fa49d7a4c6394ed36dbc509a2f078a5dc0b523) and [candidate 9c93d4a3](https://github.com/zampolit73/Misdeal/commit/9c93d4a38dbaea2aeaa39443e6033d7fec00b6e8) used the real registered offer on deal III. Godot 4.7.2 on Linux, seed 713 at launch and again immediately before start, fixed 60 Hz. The three center pairs with video ran under Xvfb at 1280×720. Five other pairs ran headless. Both jobs passed. All 44 manifest entries verified. Local headless pairs also ran before and after the [Act I melee update f1cfb7bb](https://github.com/zampolit73/Misdeal/commit/f1cfb7bb3d4fca0d1089c135e5fd201a44aadda0). All four local sets matched the CI clocks and ordered events.

- The same 4,522 tick digests cover elapsed time, hazard phase and timing, sweep damage, actor positions, HP, cooldown, hit stop, damage multiplier and target. All 794 attack, damage and sound-request events matched in order. These counts describe one side of eight pairs.
- At least half of one living costume was hidden in 474 actor-frames before the change and zero after it. Covered samples dropped from 1,858,625 of 19,903,422 (9.34%) to 260,239 of 19,964,777 (1.30%). This is a depth-ordered sample of opaque sprite pixels every two pixels on both axes during active combat. It excludes text, effects, the opening and fallen actors. It does not measure player comprehension.
- With the Ranger targeting the Armorer in the center, the two sweeps still resolve, the Mage falls on frame 419 and the party loses 209.4 HP before healing. With ordinary assault the trio loses 69.6 HP. A lone Knight focusing the Armorer loses 122.56 HP. The result opens 42 display frames later at 60 Hz in all eight unskipped wins.
- Additional headless checks covered both formations with a lone Mage, lone Ranger, Mage and Ranger, Ranger with Jack and all three heroes with Jack. All ten reached a reward. Jack was provided through the QA event outcome.
- The registered sequence passed 257 assertions in ten launches, including all three skip gestures, a second click, the restored offer and reward, loss, Last Deal, paid retry and second loss. The ordinary profile selected a naturally dealt card and reached the fourth table with one resolution. The 288-run deal-policy cohort is a model test, separate from the battle replays.
- The local GUT suite on the integrated checkout passed all 536 tests in 100 scripts (113,668 assertions, 25 warnings).

## Reproduce and review

For F5, the card becomes eligible on deal III. For a controlled battle open F6, choose the diversity412 registered III entry and select the actual Armory card. In the center formation give the Ranger a first order to target the Armorer until a personal kill, then assault. Check the warning against the floor, the first hit on two heroes, the second hit, and the last fall. A click over the future reward button should reveal the panel and leave the player in battle.

The [driver](https://github.com/zampolit73/Misdeal/blob/9c93d4a38dbaea2aeaa39443e6033d7fec00b6e8/scripts/dev/armory_campaign_visual_audit.gd) and [runner](https://github.com/zampolit73/Misdeal/blob/9c93d4a38dbaea2aeaa39443e6033d7fec00b6e8/scripts/ci/compare_armory_campaign.sh) remain on the comparison branch. Run the external driver against each imported checkout, changing the first argument to `main` for the control. Each run requires its own disposable Linux directory.

```bash
XDG_DATA_HOME=$(mktemp -d /tmp/misdeal-armory21-XXXXXXXX) godot --headless --path . --fixed-fps 60 --audio-driver Dummy --script "$DRIVER" -- live trio focus 0
```

Fixture names encode roster, plan and formation (0 center, 1 lower). CSV hashes cover the parsed ARMORY_CLOCK and ARMORY_EVENTS arrays serialized using Python JSON with UTF-8, ensure_ascii=False and compact separators. The current registered and natural-deck workflows also check the result and reward paths.

The owner clip `Misdeal_Armory_21.mp4` shows the center trio and solo focus runs. Normal speed uses a separate local master-bus capture of the new presentation with matching simulation and event logs and zero discarded audio frames. Enlarged half-speed replays are silent. The HP counter uses actual damage events. The clip is a review edit. Use the CI traces for tick comparisons.

## Verification on main

[Integration 64e6961c](https://github.com/zampolit73/Misdeal/commit/64e6961cd649566f9cfc721411bc129c11541d5f) preserved all 13 runtime blobs from the candidate. Both workflows below passed on that exact revision. The four artifact revision files matched the integration SHA.

- [Registered campaign](https://github.com/zampolit73/Misdeal/actions/runs/49506022066) ran ten launches per mode. Headless passed 257 checks. Native passed 283 including 26 screenshots. Both modes covered the click, touch and Space skips, immediate reward save, loss, Last Deal and paid retry.
- [Ordinary route](https://github.com/zampolit73/Misdeal/actions/runs/49506023281) passed 16 headless and 20 native checks including four screenshots. Seed 3 offered Ash Rest and Cursed Armory on deal III. After the reward, the table was at IV with one Armory resolution. The separate 288-run cohort passed 12,398 checks.
- The comparison video is 28.3 s at 30 fps. The companion file `Misdeal_Armory_21_Frames.html` contains synchronized 60 fps pairs for trio focus, solo focus and trio assault. All three embedded video streams decoded fully and their markers matched the trace lengths. Interactive controls and mobile layout were not verified in a browser.

## Remaining limits

Both control and candidate emitted ObjectDB warnings during fixed-fps shutdown. The ordinary and registered smoke tests now unload the scene and allow dummy audio to drain. Their final runs had no resource-in-use errors. Some RefCounted shutdown warnings remain. The development inventory reported 901 registered paths, eight legacy review warnings and zero errors. These tests do not cover a manual Windows playthrough, a physical touch device or a release build.
