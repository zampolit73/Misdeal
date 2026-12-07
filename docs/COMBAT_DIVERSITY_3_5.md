# Combat Diversity 3.5 — battle input hotfix and silhouette readouts

2026-12-07 · base `ea0426b` · player report: no way to start either new Kennels fight in F6. Screenshot shows compact placement view with the right-hand action covered by F7–F10.

## P0: actual battle input

The **QAHubSession** CanvasLayer is 300; the actual battle plan UI layer is 40. The QA toolbar covers the compact field action in its bottom-right rectangle. Previous native capture explicitly hid the toolbar; previous combat matrices called the planner method, not the player's actual button. They therefore missed the real input regression.

All actual Battle instances register a QA-only blocker group if a session exists; QA session hides its toolbar while a visible Battle is mounted in the current scene, including nested Act II road battles. No mutation of the user's F11 preference. The original keys F7/F8/F9/F10 remain active, F11 cannot restore the obstructing bar during the battle; nonbattle navigation restores normally. No F5 toolbar/autoload changes; no changes to combat or campaign input.

New dedicated **QA battle pointer and toolbar regression** uses viewport mouse motion/press/release, confirms the actual GUI hit target, clicks compact «Открыть боевой план», overview «Начать бой», order editor, target picker, cancel and classic «БОЙ». Actual combat starts and becomes live; F9 and F10 use real keyboard dispatch. Both pair B/C trio routes, normal Act I Graveyard solo classic, nested Act II Closing Market trio, then nonbattle hound gallery restoring toolbar. Local Godot 4.7.2 headless: **96/96**; new native CI captures true screenshots with toolbar preference unchanged (pending). F6 473 routes. No blanket claim about all 473 route-specific buttons from these four actual battles.

## Previous exact 3.4 native evidence

[Run 47774294958](https://github.com/zampolit73/Misdeal/actions/runs/47774294958) SUCCESS, [archive 16039887711](https://github.com/zampolit73/Misdeal/actions/runs/47774294958/artifacts/16039887711) independently downloaded, 185,897,809 bytes; SHA-256 `2b293379fc143e9491b6388821305ba45f7548ec75ae88ca553ff4716a9900b7`, ZIP CRC intact, 132/132 PNG hashes and 1280×720 dimensions verified. Native 758/758, 8 exact pairs (16 real battles), 28/28 positive enemy contact cels and facing incl 6 lunges, 10 handler hits; no natural command frames. Court, broad smoke, Combat Diversity and motion/stereo exact CI all green.

Visual inspection of the real frame contact sheets, full-size lunge/handler contact and user preparation screenshot: courtyard scale is coherent; hound bite approaches hero legs, handler reaches Knight shield in sampled contact, but name/HP readouts overlap other silhouettes in crowded melee and hound labels overlap in formation. No claim that all strike pixels physically touch all targets or that normal-speed gait is accepted from stills.

## Bounded readability candidate

Only the two original pair-art QA scenes reserve alive visible painted sprite bounds when placing the existing caption lanes. Bounds are derived from the actual frame alpha rectangle, cached per texture, transformed by live facing/scale/position. Production and old A/B/C battle lanes remain unchanged. Enemy names remain during preparation/target selection (now authentic visual names in planner) and are hidden during live combat, retaining HP/team badges; tighter floor anchors. No stat, geometry, target or timing change. No art repaint, global role replacement or new media.

[Local result](qa/combat_diversity_35/results.json): Godot 4.7.2 fixed 60 Hz headless, 1,494/1,494, all 48 exact previous compact case summaries, 24/24 full matched pairs, contact 68/68. 8,814 sampled frames / 48,608 readout rectangles, zero measured intersections with the conservative painted AABBs; zero enemy name frames during live combat. This is geometric evidence, not visual/native approval; corpse silhouettes are not reserved. Controlled command 40 valid frames, still no natural command. Existing native CI now also records caption metrics; new native capture pending. No new rights changes; prior strict release remains blocked by legacy findings.

## Next

First check exact new pointer/native artifact and paired-battle CI at next session; review the relocated bars/leaders, readability and authentic target labels at 1×, confirm user can open and start B/C in Windows. Review normal-speed motion (still not established from discrete screenshots), then original arena/role D168 gate. Do not infer art/arena or mechanics approval; preserve F5/12+XIII, Battery/Orchard B, Kennels alternatives and 14.4.
