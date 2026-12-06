# Combat Diversity 1.5 — Abandoned Apple Orchard arena art (Act II)

2026-12-06 · isolated visual review for [1.4](COMBAT_DIVERSITY_1_4.md). **Owner selected exact B (cider press yard) on 2026-12-06. A/C retained. No campaign promotion.**

## Playable review

F6 → II / БОЙ → search `diversity15`. The existing 1.4 B temporary plate is also discoverable as a control. New routes:
- A — old open apple orchard, sparse irregular trees and distant farm.
- B — abandoned cider press yard, weathered shelter as a distinct upper-background landmark. Owner-selected working QA plate; first in the candidate group.
- C — orchard beyond a broken low stone boundary, distant farm and breached wall.

Letters here identify visual plates, not the 1.4 mechanical A/B experiment. Each new scene always uses the unchanged 1.4 coordinated B mechanic and both original mirrored formations. The baseline `diversity14:orchard_b` retains its own plate and behavior. Candidates substitute only the actual arena texture, suppress incompatible inherited living-arena profile/mask and change scene/result labels. No change to the roster, timing, stats, deploy bounds, targeting, rewards, cards or saves; no global battle/F5/campaign edits.

Three independent project-reference compositions maintain the existing Act II warm weathered pixel-textured rural palette, with the landscape/landmarks above the ground required for both visible flanks and central preparation. Source plates and exact reference/creation/hash receipt: [source archive](../assets/source_archive/combat_diversity_orchard_art/README.md). Lossless 1280×720 RGB WebP runtime images; full original decoded 1672×941 pixels retained losslessly in WebP. Crop (4,2,1668,938) then LANCZOS resize. All candidates are static QA plates until a separately validated living profile exists.

## Evidence

Godot 4.7.2 local clean import, headless fixed 60 FPS, seeded real F6 launch and actual battle planner with Knight/Ranger/Mage and spread hold 3s. [Eight exact runtime records](qa/combat_diversity_15/cases.json): baseline and each candidate, two formations, six exact candidate-vs-baseline mechanical matches (start/end stats, positions/HP, bounds, winner/time, focus/warnings/releases/redirects, ordinary and marked hits/damage), actual actor and texture existence, disabled inherited profile/mask, no reward/route/save write and actual return to F6.

- `DIVERSITY15_RESULT {"cases":8,"checks":110,"failures":0,"matched":6}`.
- All four variants in layout 0: one focus, one warning, one redirect, same victory at 7.30s. Layout 1: one focus, one warning, zero redirects, same victory at 6.7667s.
- F6 catalog: 446 live routes; categories, paths and controls valid.
- Actual actor idle frame pixels and transforms extracted from both live layouts for each new plate, technically composed against the exact runtime texture. The six static review compositions show clear feet/ground on both flanks and no landmark in the combat band (world y406–538). This is not a native framebuffer or animated/HUD/native readability review. Graphics display unavailable here.
- Prior exact 1.4 main `5a8a76ab1a5b5f3df78d366ecc0e0efd4cf40c0d`: Combat Diversity, Godot smoke and Court F6 CI succeeded (47688691465 / 47688691514 / 47688691581). Dedicated CI extended with 1.5 exact audit; new runs pending at delivery.

## Gates and handoff

Owner selected exact B under D168 on 2026-12-06. The existing B texture and scene remain unchanged; only F6 and battle/result labels record the decision. Retain A/C and original temporary control. Native F6 review with both layouts remains open. Distinct role/card art, native HUD/motion contrast, natural pressure/counterplay and slot/save distribution gates remain open. The 1.4 all-win evidence did not establish natural redirected or paired strikes; 1.5 is not a balance fix. Next scoped Kennels pilot, or role art review; keep selected Battery B and separate 14.4 lifetime/rights lane. Four of eight mechanic pilots; 1.5 adds no mechanic pilot or production encounter.

Development-use asset provenance registered with exact seven file hashes (six WebPs plus .gdignore), local hashes checked; original 1.5 main c18dc9b5 GitHub development inventory passed 782/782, 0 errors (47693074821). The selection-only local rerun again passed 110/110 and all 446 F6 routes; no gameplay or asset changes. No external intake; upstream and release/distribution rights gate remains open (ten previously documented findings).
