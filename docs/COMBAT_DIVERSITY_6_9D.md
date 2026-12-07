# Combat Diversity 6.9d — Mage formation and late-cycle guard rejection

**2026-12-08 · QA-only · PR #163 · BLOCKED (casualty gate, not replay or coverage).**
Base a9de55d8f87bddc03628afde6887f79af625044f. Godot 4.7.2 stable.
Keep PR #163 stacked on #162; both draft, main remains the 46-card baseline.

## Frozen experiment

- 60 distinct natural Knight recruit/assault seeds 29401–29460, alternating VI/VII.
  Existing counterpart preference chooses naturally offered Mage recruitment only;
  never inject card, HP, formations, companions or results.
- Observe actual mounted target before battle; select **all** healthy Knight
  (>=75% actual carried HP/max) + Mage profiles, not based on battle outcome.
  49 eligible Battery offers, 11 natural no-offer; 11 selected profiles (6 layout 0,
  5 layout 1), three wounded rear (29405 Mage, 29451/29453 Ranger), both VI/VII.
- Review **all** 13 matched 6.9c profiles, not just improved examples. 52 reviewed
  control routes from the exact previous evidence reused locally; 26 fresh
  guarded3 routes (including resumed), 66 fresh routes for new profiles.
  CI recreates all 24 × 6 routes from checkout, plus every frozen probe.
- Compare default, 6.8 spread, 6.9b guarded, guarded3, and both guarded real
  Main Continue replays. Candidate changes **only** healthy-guard ranged
  defense time 4→3s; Knight 2s, source-side geometry, HP, Jack, bolt B,
  half-lane 23, factor 1.35 and both fallback policies unchanged.
  First warning locks at 1.8167s, impact at 3.1167s; earlier rear release
  might shorten late exposure, but could introduce more contacts.
- Same mounted checkpoint, offered card, actor identity/build/HP, formation,
  prior actions, gameplay RNG and all actual order/placement receipts.
  Resume matches positions, plan, combat ledger, checkpoint, terminal and
  later deals; compare complete gameplay RNG receipts, not merely seed.
  No new down or first defeat versus either control; guarded3 must also
  not introduce down versus guarded. Group mean <= spread +5pp, candidate
  no worse mean than original guard, must actually reduce bolt contacts.
  Per-case >5pp regressions explicitly recorded. Original 6.9b/c criteria
  unmodified; their old independent cohorts and coverage gates remain.

## Observed actual results

24 matched profiles, 0 replay rejects, 144 terminal route receipts (92 fresh
local +52 previously exact); 48 actual Continue pairs, 2,302 identical RNG
receipts, 18,249 checks. All 96 first target battles won, both layouts, zero
coverage errors. Candidate's timing/branch tampered receipt negative tests
rejected; exact previous 6.9b repaired archive 19 groups/5197 checks and 6.9c
13 groups/5877 checks still reproduce (6.9c coverage remains red).

| Cohort | n | Default loss/downs/contacts | Spread | Guarded | Guarded3 |
|---|---:|---:|---:|---:|---:|
| All | 24 | 44.763% /20/90 | 50.355% /6/124 | 48.692% /4/98 | 47.663% /4/99 |
| 6.9c review | 13 | 43.736% /9/38 | 45.475% /2/48 | 45.582% /0/47 | 44.779% /0/45 |
| Independent | 11 | 45.976% /11/52 | 56.121% /4/76 | 52.367% /4/51 | 51.070% /4/54 |
| Healthy guard | 22 | 46.214% /20/87 | 52.605% /6/120 | 49.862% /4/93 | 48.739% /4/94 |
| Layout 1 guard | 8 | 45.388% /7/34 | 51.894% /3/45 | 47.986% /3/30 | 45.913% /3/33 |
| Independent layout 1 | 5 | 48.237% /5/23 | 59.654% /3/35 | 55.222% /3/22 | 52.448% /3/25 |
| Wounded | 9 | 43.985% /7/32 | 46.045% /0/44 | 45.513% /0/35 | 45.291% /0/35 |

Loss is mean total carried human HP loss; downs are distinct human squads down
per first target battle; contacts are supplemental locked bolt hits. Lower mean
and preservation of fragile squads **do not excuse shifting a down to Knight**.
The frozen strict gate rejects original and short candidate for the same four
fresh profiles; default loses Mage, spread and both guards lose Knight:

| Seed / slot | Layout | Mounted Knight current/max HP | Default survivor Knight HP |
|---|---:|---:|---:|
| 29402 / VII | 1 | 149.5 /196 | 73.8 |
| 29419 / VI | 0 | 124 /124 | 109.15 |
| 29424 / VII | 1 | 138.4 /138.4 | 112.55 |
| 29433 / VI | 1 | 154 /202 | 154.0 |

At 29402 guarded shields Mage fully and reduces contacts 7→2 vs spread, yet
Knight still falls. At 29419 and 29424 the guard is at 100% max HP: raising
only percentage threshold cannot solve all four. 29421 and 29426 survive with
8.45 and 7.45 HP under both guards. 29210 short release improves loss 47.073→
36.394%, contacts 4→2; independently 29402 worsens contacts 2→5. Across
healthy guard cohort contacts rise 93→94, independent 51→54. 24 documented
nonfatal comparisons >5pp; 9 rejection receipts (8 casualty comparisons +
1 no contact reduction), zero coverage errors. **Both guard candidates rejected
for universal recommendation.** Solo and unsafe/wounded-guard fallback remains
exact historical default/spread; wounded rear is not artificially healed.

## Native/readability and follow-up

The first pre-target layout 0 Mage, layout 1 Mage, and wounded rear layout 1
profiles are 29405, 29402, 29453, selected without outcome. Three local actual
viewport input diagnostics (headless) completed 105 checks, 21 button presses,
six stage markers each, exact terminal/RNG ledgers. Strict native verifier
rejects all three as headless. Real Xvfb/GL capture CI scheduled separately
even if headless policy gate red; no rendered pixels or visual approval claimed.
Original guard only for native diagnosis; do not spend native review budget
on promoting rejected guarded3. Initial unsafe temp-home attempt was rejected
before campaign; rerun used required isolated temp prefix.

See [compact paired evidence](qa/combat_diversity_69d/results.json);
full raw logs/attempts and native PNGs are CI artifacts (14 days).
Prior exact CI 47914360326 (6.9b) and 47914360439 (6.9c) import successful,
6.9c affected-screen GUT successful, campaign jobs still in progress at observation.

## 6.9e handoff

First separate guard-survival from rear release: frozen diagnostic contrast
front defense 2s vs longer hold through first impact (4s), keep rear 4s and
geometry identical; inspect ordinary melee pressure and bolt damage by role,
actual current/max HP, build, source/formation and second/third cycle. Diagnose
all four new Knight downs plus 29421/29426 near-downs and earlier 29210; no HP
injection. Only then consider an explicit absolute survival budget (not a
post-hoc role-specific exemption), fresh independent natural seeds with both
layouts/VI–VII/Mage/Ranger/wounded. Preserve no new downs versus each control;
no aggregate loophole, no altered bolt/melee factors, no weaker coverage.
Actual native frames/owner review, separate live RNG/save migration, F5 and
registration gates unchanged. No production mechanics, art, stat, deck,
save or live registration changes in 6.9d.

## Follow-up: exact remote 6.9b green; 6.9c renderer lifetime repair

Implementation/evidence revision [2b3f6b8](https://github.com/zampolit73/Misdeal/commit/2b3f6b8acfe63493edb127fc4ed291f8de99cf49).
[6.9d workflow 47917219065](https://github.com/zampolit73/Misdeal/actions/runs/47917219065)
started on that revision (headless and native pending); subsequent repair
requires a new revision-specific workflow.

- [6.9b exact rerun 47914360326](https://github.com/zampolit73/Misdeal/actions/runs/47914360326)
  **GREEN**, 19 matched /0 rejected /5197 checks in remote job log.
- [6.9c exact rerun 47914360439](https://github.com/zampolit73/Misdeal/actions/runs/47914360439)
  GUT green; formation red (12 matched /1 rejected /5630 checks).
  Missing layout 1 Mage remains its original independent coverage gate.
  The 29203 VII guarded route also reported uninitialized RID / null texture.
  Native job started, not yet confirmed.
- Downloaded actual [formation artifact 16104205996](https://github.com/zampolit73/Misdeal/actions/runs/47914360439/artifacts/16104205996),
  ZIP SHA256 e720fe17c3acf9ae7400033fced1373c819098ba4fd4aa86fad9fb5ffa38b30d.
  Stack pinpoints battle_ds3_pass.gd:541 `_svg_decor`, dynamic load of imported
  Gothic plate during a rapid battle scene mount. Pin the exact three existing
  imported textures at script lifetime; same approved resource paths,
  tint/position/size/filter/control layering; no new image files.
- New GUT contract mounts/frees 30 panels, verifies the three textures keep
  identical instance IDs, original paths, dimensions, UI geometry/tint,
  mouse-ignoring and idempotence; 8/8 tests, 994 assertions including affected
  battle-result and relic tests. Initial test used invalid dotted node names;
  corrected fixture to proper node names, no assertion removed.
- Rerun whole 29203 four-arm group, no runtime texture errors. All pre-target,
  preparation, journal, RNG and Table Continue markers exact against remote.
  Three arms have exact BATTERY_TRIAL markers; resumed arm has one known
  `resume_leave.save.phase` difference (normal_loot vs empty), corresponding
  to periodic RunMenu autosave timing before actual Reward Continue. The
  following gameplay/build/saved state, rewards, RNG, terminal and later
  deals remain exact under existing verifier. Do **not** call the raw markers
  bit-identical or silently erase this discrepancy. Review phase checkpoint
  stability in the separate save migration gate; no criteria relaxed here.
  [Per-arm archive and rerun hashes, marker ledger](qa/combat_diversity_69d/svg_repair.json).
  Replacing the whole group in a *copy* of archive restores 13/13/5877,
  with original coverage still red (not a fresh green remote).

Repair revision [3661b3e](https://github.com/zampolit73/Misdeal/commit/3661b3e36918072de85f8fc882928641ba8de59b) published. Exact-revision CI started: [6.9d 47918089311](https://github.com/zampolit73/Misdeal/actions/runs/47918089311), [6.9c 47918089225](https://github.com/zampolit73/Misdeal/actions/runs/47918089225), [6.9b 47918089185](https://github.com/zampolit73/Misdeal/actions/runs/47918089185). All in progress at observation; no merge or visual approval.
