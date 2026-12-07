# Combat Diversity 6.9 — exact campaign RNG and role-aware screening

2026-12-07 · draft PR #163 · original checkpoint `586c01b18f30e2275ea175197e180e7c50267c90`.
Main `1bf5a9648` remains at 46 cards. Separate draft #162 at `43dacb13` remains blocked: native cohort 5 < 6 and [PR smoke 47871197963](https://github.com/zampolit73/Misdeal/actions/runs/47871197963) failed GUT. No merge. Rechecked exact 6.8 implementation `e24b1f1c`: [preparation CI 47903849599](https://github.com/zampolit73/Misdeal/actions/runs/47903849599) succeeded (33 terminal, 24 probes, 2,116 checks, 9 matched eligible triples, 2 no-offer); [pressure CI 47903849748](https://github.com/zampolit73/Misdeal/actions/runs/47903849748) succeeded (27 actual runs, 28 guard and 91 F6 checks). CI selected only two wounded probes; different local outcomes remain valid evidence of nondeterminism, not a reason to discard the 6.8 report.

## Proven first divergence and bounded fix

Instrumented the exact legacy global draws without adding random consumption. Two separate processes per problematic seed, identical declared policy. 29010 first diverged at draw 77 (zero-based): candidate shuffle versus one more Knight idle-loop draw; target Threadbare Theatre vs Black Crossing, both 231/374 HP. 29016 first diverged at draw 57: Knight idle-loop draw versus candidate shuffle; Gallows Volley (378.4/378.4, formation 1) vs Funeral Procession (231/231, formation 0). Both occur before the target. Rendering/scene exit can change the count of idle animation draws, which were consuming the same RNG as schedules, formation, event and reward generation and combat opening cooldown. Schema-3 did not store global RNG state.

Implemented a **versioned, explicitly opt-in isolated QA candidate**: `scripts/core/act1_random_streams.gd` separates campaign, reward, combat and cosmetic PCG streams; independent Fisher–Yates permutations; exact int64 states in the actual checksummed atomic save payload; validation rejects missing/malformed/mixed QA saves. Legacy F5 and historical tests use their unchanged global calls and original schema-3 shape; live migration/production activation is NOT approved or claimed fixed. No changes to approved art, stats, timers, F5 deck, reward rules, enemy identity or Act II. New seed mapping intentionally produces new natural profiles; old 6.8 receipts/inputs unchanged. Do not conflate new seed with exact restoration of old global state.

Real Table -> Main -> Continue initially exposed one additional state defect in 29016: `castle_memory_pending_facts` (promise_heard) consumed by cached offer re-presentation. In the candidate only, cached resumes no longer consume another narration; new deals still do. Save-state receipt includes every persisted field, not only HP. Actual resumed and uninterrupted natural VII probes for 29010 and 29016 match all prior choices, full mounted state, target, actors, formation and 38/40 exact gameplay draws respectively. New targets Gallows Volley and Court of the Mute; both originally wounded seeds no longer count as wounded under the new mapping, but were explicitly retained as diagnostic inputs. Cold restore/perturbation/malformed state/ordinary activation guard 22/22 in two processes. Legacy F6 damage routes 91/91; targeted GUT (BattleUnit, build/relics, Art Correction 8, Living Arenas) 44/44, 23,514 assertions, one existing transparent-frame repair warning. One engine crash before a probe and one dummy renderer null-texture error at terminal run_end; preserved rejected receipts and repeated the entire affected route group serially. No error whitelisting. Both were green on repeat; underlying engine flakiness remains open. New exact CI pending.

## Actual role-aware screening (not accepted)

Compared four actual target preparations: default, spread Defense 4s, quick Defense 2s and screen (healthy Knight >=50% preferred; otherwise highest current HP; front toward actual operator, ranged behind/outside predicted 46px lane, Defense 4s then Assault; solo unchanged). All positions chosen via native clamp and collision checks; never move Jack or alter HP, attack, hazard, source or art. Actual horizontal lane locks at warning time, so this is only a preparation, not a guarantee of shielding or invulnerability.

Same 9 primary and 24 wounded declared inputs. Select all natural eligible <75% mounted humans before any target outcome. Two wounded profiles (Mage/Ranger 29020 VI and VII). Added the two already declared problematic VII inputs as diagnostics, not substitutes. Local Godot 4.7.2 fixed 60 Hz: 52 final terminal routes (36 primary + 8 wounded + 8 diagnostic), 33 natural probes plus four separate exact-resume probes; 13/13 exact four-way groups, 11 eligible/2 no-offer, 44/44 actual target wins and reward/Continue/single resolution. 3,407 strict verifier checks. New cohort revealed 45px clipped edge warning: 6.9 independently verifies exact intersection of 46px lane with authoritative 90,279,1080,163 arena and safe points; old 6.8 verifier still requires its original 46px contract. Mutating prepared point or RNG receipt was rejected.

| Actual first fights | Default | Spread 4s | Quick 2s | Screen |
|---|---:|---:|---:|---:|
| Primary 7 wins each: mean loss % |31.766|28.167|30.275|35.374|
| Primary human downs |1|0|1|2|
| Primary bolt contacts |14|10|12|13|
| Wounded 2 wins each: mean loss % |61.557|22.578|22.578|43.306|
| Wounded human downs |1|0|0|1|
| Wounded bolt contacts |5|2|2|3|
| Diagnostic 2 wins each: mean loss % |34.079|39.299|35.773|42.025|
| Diagnostic human downs |0|0|0|0|

Three new individual downs compared to default: Knight 29001 recruit VII (screen saves Mage but kills Knight, loss 88.87%; spread 51.23% with no down), Ranger 29001 VII (new Mage down), Mage 29020 VI (new Ranger down). Screen protection gate FAIL exit 1 despite exact replay PASS, with no lower criteria. Spread is promising in this small sample, not a blanket recommendation. No causality asserted for XIII. Native visual/owner review, independent registration and live deck remain separate gates.

Next 6.9b: preserve the first screen as rejected evidence; test a predeclared role/health policy that restricts front screening to healthy Knight + ranged, and uses spacing/shorter hold when no healthy guard. Test every declared profile, including naturally occurring healthy Knight+ranged/trio holdout selected only by pre-target roles/HP. Require no new individual casualties or defeat, comparable pressure, repeatability on exact native checkpoints. Then consider production RNG migration separately with old-save compatibility, new-run entropy, broad F5 regression and owner/native gate. No merge of either draft PR.

[Compact actual receipts](qa/combat_diversity_69/results.json) · [replay driver](../scripts/dev/battery_campaign_replay_run.gd) · [strict verifier](../scripts/ci/verify_battery_campaign_replay.py) · [CI workflow](../.github/workflows/battery-campaign-replay.yml).
