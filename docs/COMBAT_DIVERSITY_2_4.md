# Combat Diversity 2.4 — Orchard reach-aware ambush

2026-12-07. QA-only experimental implementation; no runtime evidence yet. Base: `857c1bc7f597db515a10af0d84a09db7d00002ad`.

## Motivation

1.4 had five redirects in exposed B openings and no actual redirected native hits in any natural case; no paired focus hits. All 64 fights won. Preserve the exact selected cider-yard background B and old art/QA routes. Separate mechanical and art comparisons.

## F6

Search `diversity25` in Act II / БОЙ. A ordinary target choice; B original 4.2s focus; C reach-aware focus up to 6s. All three use the exact same selected background and same encounter, formations, native stats and controls.

C evaluates candidate living Ranger/Mage more than 135 floor units from another living human, within 560 units of slinger. Estimate each attacker's straight-line travel into native min/max attack range, using current movement speed, remaining attack cooldown and hit stop; minimize the slower estimated time, reject if over 6s. No guaranteed reach: bodies, floor boundaries, motion and native combat may invalidate estimate. This changes target selection and maximum duration together, not a one-variable experiment. Warning remains 0.85s with no forced attack. Existing rejoin, Knight interception and death/terminal cleanup preserved. Solo plus Jack does not qualify. No forced damage, movement, speed, stat changes or global AI change.

## Verification

New audit reuses legacy controlled fixtures separately for B and C; runs 32 matched triples (96 natural fights), eight party profiles, two formations, packed/spread plans, fixed seed 713 and 60 fps. Checks matched starting positions/stats, exact solo/solo+Jack result, cleanup, ordinary strikes and measured HP deltas. Logs per-case rows, aggregate wins/HP/redirected hits/paired focuses/warnings, test summary. Legacy audits remain. Actual success of C requires real redirected hits and paired pressure, not merely passing technical checks or a controlled fixture. Inspect natural logs and compare to historical A/B; add authentic inherited Act II profiles, role/arena/card/native/readability and slot tests before production. No local Godot binary or network checkout in this session; CI is configured but not confirmed. No numerical results claimed. Prior 2.3 exact CI all green.

Next: inspect new CI and correct failures if necessary, evaluate natural C pressure and add inherited cohorts; then Chain Ferry follow-up. Keep 12+XIII/F5/save/rewards and rights lane 14.4 unchanged.

## Verified CI results

**Verified Orchard 2.4 CI (2026-12-07):** [96 actual rows](qa/combat_diversity_25/cases.json), exact main 76a3023 [Combat Diversity 47763301527](https://github.com/zampolit73/Misdeal/actions/runs/47763301527), Court 47763301516 and broad smoke 47763301720 all green. 1385/1385, 32 triples, 466 F6. Wins A/B/C 32/32 each, human HP loss 845.3/803.1/788.7; redirects 0/6/6, paired focuses and genuinely redirected hits all zero. C fails natural follow-up pressure hypothesis; diagnostic only. Inherited Act II pressure still untested.
