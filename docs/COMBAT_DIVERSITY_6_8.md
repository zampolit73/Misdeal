# Combat Diversity 6.8 — real campaign preparation and wounded counterplay

2026-12-07 · draft PR #163 · based on remote revision `c3fd8cdf6fa7bbcea83c949c439115c648c0afb8`. Main `1bf5a9648` still 46 cards. #162 still held (native five genuine wins; minimum six). 6.7 [CI 47900637450](https://github.com/zampolit73/Misdeal/actions/runs/47900637450) was startup_failure with zero jobs; retry rejected with HTTP 403. Cause unproven. Quote the workflow's on key for standard YAML parsing and trigger a fresh run on the new revision; do not treat this as an established fix.

## Contract

QA only, same isolated native UI campaign infrastructure and 46-card historical pool as 6.7, fixed B lane, selected A operator/sentries, 1.35 bolt coefficient. No change to production HP, damage, AI, timing, cards, pool, art, save schema, or F5. Three arms use default untouched assault/nearest; legal alternating edge spread + Defense (4 seconds) then assault/nearest; same spread + Defense (2 seconds) then assault/nearest. Move only editable human units, not Jack. Native planner, positions, clamping, overlap, staged plan executor, actual health, contacts and journals verified. No writes after start; real reward, Continue, Last Deal and downstream choices.

Nine frozen input triples from 6.7, including both no-offer controls, plus 24 pre-target natural scans (two waves of 12 declared before target outcomes; second wave added after first found just one qualified wounded profile). Wounded prefix chooses first actually offered eligible combat rather than artificially setting HP. Select every actual eligible case with at least one mounted human below 75% effective max HP, never select on fight outcome. Probe stops before the target combat or reports no offer / earlier terminal. Every selected case attempts all three modes. Retry only the whole rejected triplet once, serially; require exact campaign prefix, target card, initial save/build/actor state and probe receipt in all arms. Preserve rejected and unresolved records separately. Reproducibility failure is a hard gate, not a passing subset.

## Local Godot 4.7.2 fixed 60 Hz

42 complete isolated campaign processes, 24 prefix probes, all process exits zero; 2,672 independent verifier checks. Primary 27 terminal processes: seven exactly matched target triplets; two no-offer triplets without replacement. All seven default first-battle receipts EXACT vs 6.7 1.35. 21/21 first wins, native UI Continue/reward and single target resolution.

| First fight, seven matched target triples | Default | Spread + defense 4s | Spread + defense 2s |
|---|---:|---:|---:|
| Wins | 7/7 | 7/7 | 7/7 |
| Mean carried human battle HP loss | 39.519% | 33.270% | 33.011% |
| Maximum loss | 67.846% | 48.427% | 49.508% |
| Human downs | 1 | 2 | 2 |
| Bolt contacts | 17 | 17 | 18 |
| XIII reached / won (descriptive only) | 6/3 | 7/3 | 5/1 |

| Case | Default loss % | Spread % | Quick % | Downs default / spread / quick |
|---|---:|---:|---:|---:|
| Knight 29001 recruit VII | 52.41 | 45.26 | 42.36 | 1/0/0 |
| Ranger 29005 recruit VI | 27.81 | 23.55 | 23.55 | 0/0/0 |
| Mage 29002 baseline VII | 25.26 | 19.46 | 19.46 | 0/0/0 |
| Mage 29004 baseline VII | 67.85 | 46.93 | 46.93 | 0/1/1 |
| Ranger 29004 recruit VII | 54.04 | 48.43 | 49.51 | 0/1/1 |
| Knight 29003 baseline VII | 33.59 | 33.59 | 33.59 | 0/0/0 |
| Ranger 29001 baseline VII | 15.67 | 15.67 | 15.67 | 0/0/0 |

Both plans lower aggregate loss in five of seven, tie two, but introduce two new casualties (Mage in Mage-led duo and Ranger in Ranger-led trio) while saving the initially downed Ranger in Knight-led duo. No blanket recommendation. No causal XIII inference: build, post-target reward and offers can differ.

### Wounded probe and exact pairing gate

20/24 eligible, three selected: Knight 29010 VII (231/374, 61.8%), Knight 29016 VII (330/473, 69.8%), Mage 29020 VII (Mage 37/37, Ranger 83.925/112.5, 74.6%). Only Mage 29020 correctly replays actual probe: all three win, carried loss 77.589/58.024/58.024%, downs 1/1/1, contacts 1/2/2, three reward/Continue receipts. Not a general wounded result. Combined matched 8/8 wins per preparation, mean lost 44.277/36.364/36.138%, downs 2/3/3; 24 genuine target Continue/reward receipts. Do not mix unmatched data into these figures.

Initial Knight 29010 triplet changed at V (quick 264/407, different prior actions); rerun reached common 231/374 but changed target Black Crossing → Threadbare Theatre relative to probe. Initial and serial rerun Knight 29016 arrived full 231/231 rather than wounded probe 330/473; target Funeral Procession rather than Threadbare Theatre. Exact gate blocks two triples after their full retry. All four rejected triple records (12 terminal routes) remain in the evidence with raw-log and prefix SHA256; the two retry attempts are NOT part of the matched subset. Same seed alone is insufficient. Cause unproven; no further seed cherry-picking.

Verifier reproduced exit 1 with `BATTERY_PREPARATION_PAIR_GATE_BLOCKED 2`. Negative falsified placement receipt rejected independently (prepared points not actually used). Existing F6 damage route/replays 91/91. No new native visual run. New workflow exports all raw logs, revision and full JSON even on gate failure; exact new CI pending.

[Primary input](qa/combat_diversity_68/cases.txt) · [Wounded input](qa/combat_diversity_68/wounded_probe_inputs.txt) · [Compact actual receipts](qa/combat_diversity_68/results.json) · [Full replay](../.github/workflows/battery-campaign-preparation.yml). Compact receipt removes duplicated preparation state/plans only when equal to the mounted pre/plans; CI writes full evidence.

## Decision and handoff

Keep 1.35 isolated; do not promote 6.8 or register Battery in F5. The candidate presents real pressure, but spread plus fixed Defense does not reliably protect fragile roles. Next 6.9: diagnose exact save/RNG replay divergence first (real isolated save checkpoint and all relevant RNG streams; verify exact target offers, actors, formation, build and previous choices, preserve real player randomness); then role-aware screening/telegraph-side preparation tested on matched wounded and ordinary cases. Require independent reproducibility gate, no new casualty tradeoff as a generic recommendation, owner/native visual review, independent identity/registration and separate live-deck policy. Preserve the declared inputs and both draft PRs. Do not lower the Kennels native gate or merge main merely because the matched subset passed.
