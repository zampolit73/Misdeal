# Combat Diversity 6.9h — deterministic Reward checkpoint (2026-12-08)

**Exact Reward CI verified green:** [47992854839](https://github.com/zampolit73/Misdeal/actions/runs/47992854839), exact code 7977370, artifact 16137312932 independently downloaded with SHA-256 6bdc711d4bb363f22fd2ab8996b324d0784d377bf2c12e5e666481585724bba6. Full raw logs rechecked identical results (60 fixture processes, 8 natural routes, 1610+807 checks, six negative rejects, GUT 21/21 1417); all 35 exact process receipts and four natural matched trajectories also equal local gameplay/state receipts. [Remote evidence](qa/combat_diversity_69h/reward_remote.json). Native/pilot exact next [47994151790](https://github.com/zampolit73/Misdeal/actions/runs/47994151790) / [47994151879](https://github.com/zampolit73/Misdeal/actions/runs/47994151879) pending; tactical REJECTED, both drafts held, no live RNG migration.

Stacked draft #163, `art/battery-role-concepts`; baseline 6.9g evidence `e702939e`, #162 separate draft. This is a **save-boundary repair**, not an accepted tactic or the live Act I RNG migration. Preserve owner-approved A operator/sentries, B arena/lane, 1.35, production stats, deck, encounter registration and F5 campaign rules. No merge.

## Diagnosis and implementation

- Victory in actual Battle wrote schema-3 Reward with phase `""` while `RunMenu` later wrote the mounted reward mode on a 0.5s timer. This explained the raw phase differences in 6.9f retries. `RunSaveService.initial_reward_phase` is a pure classifier shared by Battle and Reward: major upgrade takes precedence, then death wager / crypt guard elite / normal loot. It neither generates offers nor consumes RNG. Legacy blank phase remains valid; the existing explicit bonus phase resume behavior remains.
- Reward's real pending choice now checkpoints after setup (including after major→card reward and wager→bonus), once the scene owns current_scene; subsequent phase changes synchronously. Cached upgrade order and wager artifact are committed before player input, not dependent on a timer. Presentation-only empty-path QA does not write. Existing atomic validation/checksum/backup retained. No save schema bump, no new persistence field or RNG stream activation.
- RunMenu's signature includes exact phase and state, excludes only saved_at; explicit save and periodic autosave use the same signature. In-flight/completed reward and no-option screens are not safe. No art, animation, payout, reward availability, or combat change.
- Field audit now explicitly checks that the sole extra script variable `act1_random` is an object outside FIELDS (validated optional top-level int64 QA receipt), and checks that the ordinary schema excludes it. All 71 persistent fields remain audited; test creates its formerly missing isolated .tmp directory; no relaxed assertion.

## Verification (Godot 4.7.2, local headless)

New `scripts/ci/run_reward_checkpoint.sh` with actual scene driver, strict verifier and six negative controls; [compact evidence](qa/combat_diversity_69h/reward_checkpoint.json). `reward-checkpoint.yml` archives raw stdout, full receipts, GUT and RNG guards for the exact revision.

- 40 mounted fixture processes (five reward modes × five exact/three ordinary paths). Explicit synthetic post-victory fixture uses Knight + wounded Mage 77 HP, 123 gold. Direct mount; immediate Main Continue from canonical victory save; old blank schema-3 Continue; idle actual periodic autosave + Main; actual Pause Save + return confirmation + Main Continue. Main/choice/save operations are real scene button signals (headless, not native pointer). Every exact arm matches entire choice/state/three gameplay RNG states and downstream emitted real next-deal checkpoint. Ordinary global RNG remains unchanged (no cross-process ordinary seed equivalence claim); exact choices/state within each resumed path.
- Ten additional cold restart pairs (five modes × ordinary and exact). 20 separate OS processes using matching dedicated temporary disk profiles; writer exits to Main, reader starts new process and invokes real Main Continue, exact choice/phase/HP/state, and exact gameplay stream states when opted in. All 60 fixture processes, **1,610 in-engine checks**, **807 strict verifier checks** including natural paired evidence. Zero script/engine errors in final fresh suite, including exit. Six deliberately corrupted logs (blank phase, changed offer, altered cold RNG, bad natural phase, altered HP and missing victory) rejected.
- Actual next table deal must be persisted by periodic writer, without forced checkpoint. Fixed-fps early harness initially hit teardown audio errors (`d367_deal_b_oak.wav`, duration 0.62s); waiting for actual wall-clock mixer tail before teardown resolved final fixture/natural run, no runtime artist change or ignored errors. Final strict verifier rejects every ERROR including exit; previous tactile/RID issue in other campaigns is not thereby solved.
- GUT 21/21, 1,417 assertions (run save, relic reward, alpha crop); isolated RNG smoke 21 exact + 1 ordinary refusal. Initial GUT failures from old field audit/missing directory recorded and corrected. Natural preliminary comparison revealed cosmetic-only drift after Battle result; exact disk/live cosmetic states separately logged. Cosmetic timing is deliberately outside the three gameplay RNG stream equivalence gate; do not claim all four streams equal across extra UI mounts.

## Four natural matched Battery victories

Real pre-6.9g historical campaign selection policy, target VI/VII (these four VII), approved B lane and 1.35, exact existing depth40 plan. Direct vs return to Main **before** reward opens, then ordinary existing Reward Continue and terminal route; no injected HP/offers/battle outcomes. Actual disk phase at Battle victory, mounted reward, resume_leave and resume_return all same; entire persistent state/choices, gameplay RNG, mounted plans/journals/terminal summary match across arms. All four also match archived 6.9g depth40 gameplay RNG, prep/journal and terminal summary exactly (raw phase itself is intentionally repaired).

| Seed | Phase | Gameplay RNG receipts per arm | Final XIII outcome |
|---|---|---:|---|
| 29211 | major_upgrade | 52 | defeat |
| 29203 | normal_loot | 39 | defeat |
| 29402 | normal_loot | 54 | defeat |
| 29718 | major_upgrade | 51 | victory |

8 terminal routes, 196 × 2 exact RNG receipts; no engine errors in fresh final suite. Reproducible test code and hashes retained; raw historical 6.9g unchanged. These are four actual natural controls, not a promotion of tactical depth40 or all 66 saves.

## Next gate

1. Exact Reward Action verified green above; review new native retry 47994151790 artifacts/jobs (prior 47988831138 failed 2/3). Prior 6.9g tactical rejection (13 individual guard deaths vs default and independent wounded layout1 missing) remains. Intermittent RID/older native failures remain separate.
2. Isolate rear **second ASSAULT weakest** versus depth40 nearest and 6.9g first-stage weakest, with exact same nearest initial hold, 2s front / 4s rear, A/B art/factor and placement. Freeze a natural independent cohort before outcome; full all-controls no-new-down, exact replay, mean/contact, both layouts/ranged roles and wounded coverage before any acceptance. Diagnostic subset can reject, cannot promote. Preserve all past raw receipts; use newly canonical phase only on fresh runs.
3. Production RNG migration is still blocked by separate old-save/F5/ordinary isolation and player/native/registration gates. Do not merge #162 or #163.
