# Combat Diversity 3.7 — stable Kennels target identity

## Defect and bounded fix

In the original B/C role candidates, the native 3.5/3.6 images showed names of the two hounds displaced independently from the health bars, sometimes alongside the other hound. Actual pointer testing exposed a second issue: a static hound's name could jump by a whole lane between idle cels (old intended point at y=470.7764, new name center y=410.2764). A name therefore was not a reliable selection surface.

Opt-in for the two original pair-art QA scenes only: the existing enemy name and HP badge/bar share one collision-resolved block, with a 2px name-to-bar gap and a shared horizontal center. If displaced, retain the existing HP leader. Reserve the union of all painted idle cels while preparing (including friendlies), not a fluctuating painted frame; active combat retains per-cel bounds and the original HP-only enemy HUD. The planning picker recognizes the visible joined name and HP badge/bar as the same enemy, before its legacy near-body fallback. Numbered body markers and cancel/clear remain valid. Production code defaults to the prior behavior, no change to target selection rules, damage, mechanics, art, or campaign.

## Local verification (Godot 4.7.2, fixed 60 Hz headless)

[Results](qa/combat_diversity_37/results.json): actual F6 pointer smoke 350/350 across six real routes (both formations of B/C, solo/trio, standard Act I classic and nested Act II). For each of four candidate cases: 60 unforced idle frames, all three actual texture cycles change but their name/bar rectangles remain fixed; 24 actual label/bar targets and four numbered marker targets assigned to their exact intended weakref/spawn slot, verified via hover, actual press/release, current editor target, then clear. Open/start/replay/back remains accessible. New native picker captures required for all four formations in the pointer CI. No local native display; no visual acceptance claimed.

Matched natural pair audit 1495/1495, 24 exact full mechanical pairs, all 48 previous compact rows identical, 8814 frame samples / 48608 readouts, 3456 joined name/HP samples, zero incorrect ownership or other captions intruding into joined block, zero measured painted body intersections, 68/68 enemy contacts incl 14 lunges. No save, reward or campaign mutation.

## Previous native 3.6 evidence

Exact fed3b01 [native motion run 47779785470](https://github.com/zampolit73/Misdeal/actions/runs/47779785470): headless matrix job SUCCESS. Independently downloaded and verified archive digests, CRC, evidence SHA256, full decoded MP4 frame count, dimensions and cadence (1280×720/60fps); three examples available at this checkpoint:

| Case | Artifact | Frames / samples |
|---|---|---:|
| B formation 0 Knight | [16041892643](https://github.com/zampolit73/Misdeal/actions/runs/47779785470/artifacts/16041892643) | 522 / 516 |
| B formation 1 trio | [16040734542](https://github.com/zampolit73/Misdeal/actions/runs/47779785470/artifacts/16040734542) | 500 / 494 |
| C formation 1 Knight | [16042705807](https://github.com/zampolit73/Misdeal/actions/runs/47779785470/artifacts/16042705807) | 516 / 510 |

B solo and trio chronological 2fps samples from the uncut actual recording reviewed: real intro, warning/path, approach/contact, defeat and victory; old names detach and some hero labels move in crowded melee. No human normal-speed aesthetic approval implied; full video and actual telemetry available. Three remaining native cases (including two mid-lunge Ranger hit cases) still pending independent verification; next session check all exact artifacts. Current 3.7 has new native pointer/pair/motion CI, not yet verified.

## Next

After native 3.7 field/overview/picker inspection and remaining 3.6 video checks, continue D168 review of Kennels B art/arena, then Armory original role concepts (the existing sweep A/B/C controls remain diagnostic). Do not infer art/arena or mechanics acceptance. Production F5/12+XIII and all earlier controls, Battery/Orchard B and 14.4 rights lane preserved.
