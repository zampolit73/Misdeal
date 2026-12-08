# Last Battery 6.15 — off-deck natural policy and old-save fixture

2026-12-08. **Model-only PASS**, not a live deck change. Based on 6.14, same staged canonical card and independent encounter.

## Candidate policy

The production list remains the 47-card stacked prerelease base (main 46); no modification of RunState, actual RNG or save schema. Disposable exact debug/headless driver `battery_natural_deck_smoke.gd` appends the existing tier-1 card to its own in-memory remaining pool after normal reset; fixture 48. Uses current real offer/meddling/wager/hold/choice/formation and Fate Spread logic, fallback global RNG seeded only for this model. Forces model-only resolution of each selected card to sample offers, not to measure wins, progression HP, economy or actual player draw frequency. No forced early/late offer. Actual eligibility remains VI onward; tier 1 normally covers VI–VIII. No new design decision about guaranteed frequency.

Two fresh disposable processes: 96 fixed seeds ×3 protagonists = 288 role/seed pairs each; exact identical raw summary, 13,563 checks per arm, 27,126 total checks, no engine diagnostics or exit errors.
- 89/288 runs offered Battery (30.90% in this policy/sample, not a production probability): VI 35, VII 26, VIII 28. No raw or Wizard-modified offers I–V. Per protagonist Knight 34/96, Ranger 21/96, Mage 34/96.
- 57 choices, 32 rejections, 31 holds all returned (2 at intervention), one identity, real same formation on retry, one Fate Spread resolution, original XIII preserved. No forced combat result claim.
- Actual on-disk schema-3 fixtures for both prior pool sizes 46 (main without Kennels) and 47 (stacked prerelease), with an existing offer, no QA RNG. After setting up separate 48-card model, apply prior data, compare all state fields, explicit offer and remaining IDs, no last_battery, prior file bytes unchanged. These are authored compatibility fixtures, not a user's save or a historical F5 playback. GUT existing general save suite 14/14 (275 assertions).

[Evidence, exact receipts/log digests](qa/combat_diversity_615/deck_candidate_evidence.json). Strict verifier rejected early offer, loss of older fixture, fresh-process mismatch and exit leak. New `battery-deck-candidate.yml` independently runs two exact models and save GUT; CI pending.

## Remaining release conditions

Canonical actual X11 [48057237791](https://github.com/zampolit73/Misdeal/actions/runs/48057237791), full native boot [48057237179](https://github.com/zampolit73/Misdeal/actions/runs/48057237179) at 6.14 pending; owner art review, natural real campaign routes and broad production loading/startup/frame/peak-memory gate remain. Stacked #162 [47871182447](https://github.com/zampolit73/Misdeal/actions/runs/47871182447) headless PASS, native FAIL; independent blocker. Legacy/distribution rights gate remains. No merge, no live admission.
