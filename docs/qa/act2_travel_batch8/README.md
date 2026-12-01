# Act II · Cinematic Travel Batch 8 — early road candidate and integration

Standalone F6: `scenes/dev/act2_travel_batch8.tscn`. Z/X switches location, Left/Right outcome, 1/2/3 party size, Q/E roster, P pause, R replay, H hides interface. The authoritative run resolver commits the choice in an isolated in-memory run; no changes to campaign or saves. The exact five outcomes are now also routed in the full isolated development deck.

| Card | Actual outcome | Staging |
|---|---|---|
| #5 Wheel wager | wager / refuse | Six coins on the existing tool crate, wheelwright reaches then bends into his work area; refusal leaves him idle. Resolver actually grants 6 gold, adds 9 debt and wheel fact. No separate gold transfer/repair cost or fully animated axle replacement is claimed. |
| #6 Bread with a crown | take_ration / pay_for_family / leave | Exact Gart with loaf, then empty-hand gesture. Ration shown on the actual grain crate rather than clipping through hero shield; paid family receives bread, witnessed by the child; purse on crate. Leave shows neither transfer. Actual ration capped at +18 HP, family costs 15 gold and later ledger check costs 5 rather than 14. No invented grain proof. |

## Source and calibration

Exact art references unchanged from main `8ad8dc1e9df78dc0c38feeacdf147e5118779f6b`:

- `assets/pixel/act2_southern_road/cards/act2_wheel_wager.webp`, blob `eef51ecea7c313b4609295c7fff0848dd91ff8b3`
- `assets/pixel/intro/act2_gateway/gart_mill.webp`, blob `aa974507a12c8a5210a37e590db3f4905caa1c6e` (actual #6 offer art)
- `assets/pixel/travel/act2_batch7/gart/gart_offer.webp`, blob `8898907b1ca4f5a107886832020569f46a3cb66c` — exact previously generated empty-hand pose reused directly, as well as registered purse and heroes.

[Production briefs](PROMPTS.md). Four built-in ImageGen originals kept lossless in `assets/source_archive/act2_travel_batch8/`; two original plates resized to 1280×720 and nine independent alpha cels in `assets/pixel/travel/act2_batch8/` (three redundant/unused cels left only in source sheets). Reproducible packing: `python tools/art/pack_act2_travel_batch8.py`. Threshold near-zero alpha and measured gutters; no anisotropic stretching. No external intake. Commercial release audit still outstanding.

- #5 attached wagon wheel 130 px / approx. 1.30 m, floor y491, depth slope .43. Crouching posture scales according to source relative to adult standing height. Crate front uses exact plate UVs; coins stay on actual crate surface.
- #6 mill doorway 190 px / approx. 2.10 m, threshold floor y450, slope .40; counter and open road cross-check human scale. Branch-specific actor marks avoid layering the party across the handover. Align family loaf to the previous Gart handoff, use the exact earlier empty-hand Gart pose; purse and loose loaf stay at a physical crate anchor.
- Measurements are artistic perspective estimates, not canonical world-unit dimensions. Walk gait and facing reuse the approved hero clips; static NPC poses switch discretely, not continuous skeletal acting or new hero eating/grasping animation.

[Static composition review](composition_review.jpg): 15 selected frames from 35 CPU compositions of actual Godot textures, dimensions, transforms, facing, Z ordering and plate UV foreground masks. One review iteration removed the loose loaf on the knight shield and flying purse. This is not a native-rendered video; hand contact and animation cadence must still be checked in Godot graphical F6.

## QA

- Godot 4.7.2 headless: `godot --headless --path . --script scripts/dev/act2_travel_batch8_smoke.gd` **8317/8317** (35 exact outcomes/rosters across 17 samples), no failures. Exact prices, capped healing, wheel fact/debt, geometric scale and sole contact, direction, clear waiting silhouettes, exact foreground, branch-only props, grounded purse/loaf, presentation cannot mutate state.
- True event resolver #6 changes the later ledger price only on family payment; invalid 14-gold payment rejected, exact 15-gold boundary works, no grain proof. #5 debt repayment verified through the actual next battle-result resolver with controlled victory, not a natural fight.
- Previous integrated Batch 7 deck regression **843/843** (31 cases). At the time of the standalone candidate, full F6 had 22 locations / 58 films; now 24/63. Cards, campaign, Act I, rules, combat, balance and saves unchanged.
- License inventory: **576/576**, 0 errors; eight pre-existing release warnings.
- Native visual acceptance open. The exact five outcomes are integrated in full F6 via the existing presentation-only player after a single successful resolve; 24 / 63.


## Full F6 integration — 2026-12-01

- `godot --headless --path . --script scripts/dev/act2_travel_batch8_deck_smoke.gd`: **466/466**, 15 outcome/party-size cases, actual #5→#32 wheel prerequisite, #6→#27 actual ledger discount and documented proof only on check, exact 15-gold gate, capped HP, actual battle signal repayment (controlled fixture), exact props, single skip/timeout, committed fallback.
- Standalone **8317/8317**; Batch 5 deck **771/771** (actual #6 witness test now waits for its film); Batch 7 deck **843/843**.
- Full natural route `act2_southern_road_deck_smoke.gd`: **3157/3157**, XIII victory with Ranger 20.125 HP, unchanged. All zero failures.
- Existing assets/standalone scenes preserved. [Combined native review checklist](../TRAVEL_I_II_NATIVE_REVIEW.md). Native visual acceptance remains open; no campaign integration.
