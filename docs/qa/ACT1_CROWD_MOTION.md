# Act I · Bone Swarm and Ossuary Gate in motion

16 December 2026 · Godot 4.7.2 Linux · [Prior trios and playthroughs](ACT1_COMBAT_PACE_25.md) · [Per-pair results](crowd_pairs.csv)

## Campaign scope

The campaign mounts the existing Bone Ritual presentation stage after spawning the party and enemies in these two encounters. Bone Swarm assigns four separate approaches in spawn order, with the second and third thralls taking the outer lanes. Ossuary Gate uses the existing guard, bellkeeper and thrall treatment. Presentation includes the 2.5 hero poses, shifted readouts, depth, impact reactions and contact effects. No new art, enemy data, order rules, probabilities, save fields or audio assets were introduced. Ordinary F6 cards for these two encounters keep the original layout. The existing Bone Ritual comparison entries are unchanged.

## Visibility

| Encounter | Formation | Samples | Prior | Updated | Longest updated streak |
| --- | --- | ---: | ---: | ---: | ---: |
| Bone Swarm | Primary | 2347 | 341 (14.53%) | 1 (0.04%) | 1 |
| Bone Swarm | Alternate | 2140 | 468 (21.87%) | 19 (0.89%) | 1 |
| Bone Swarm | Both | 4487 | 809 (18.03%) | 20 (0.45%) | 1 |
| Ossuary Gate | Primary | 6426 | 599 (9.32%) | 25 (0.39%) | 17 |
| Ossuary Gate | Alternate | 6121 | 1460 (23.85%) | 17 (0.28%) | 3 |
| Ossuary Gate | Both | 12547 | 2059 (16.41%) | 42 (0.33%) | 17 |
| Both | Both | 17034 | 2868 (16.84%) | 62 (0.36%) | 17 |

Every third live simulation tick, sample opaque sprite pixels at a two-pixel stride in draw order. A sample counts once when any living unit is at least half hidden by other living units. Percentages pool samples, giving longer fights more weight. Streaks are consecutive sampled ticks. This approximation excludes effects, captions and terrain. It does not measure how easily a human follows every contact.

In 72 pairs the affected sample count fell, in 0 it was unchanged and in 0 it rose. The 72 paired traces matched for simulation, 12,236 events, starting units, first damage, hit counts, incoming damage, battle duration and outcome. Trace inputs include position, HP, cooldowns, hit stop, live state and target index per unit per tick. Event hashes cover attacks, damage, healing and sound requests, not an audio waveform.

## Replay and boundaries

- [Alternate formation and motion](https://github.com/zampolit73/Misdeal/actions/runs/49639116707) at `648b05c5`. Xvfb and GL compatibility at 1280×720. Seed 713 selected alternate spawns, checked against actual enemy positions. Captures at 20 fps cover the first ten seconds or end of combat for Assault with the trio and with Ranger plus Jack. The mask check runs through the entire fight.
- [Primary formation and GUT](https://github.com/zampolit73/Misdeal/actions/runs/49639375939) at `49c5a12d`. Headless with the stored formation set to zero. GUT passed 544 of 544 tests in 101 scripts, with 26 warnings.
- Both branches compare the candidate against the two battle scripts restored from parent `df0a6dd` using separate temporary profiles, dummy audio, seed 713 and a fixed 60 Hz clock. Start directly in a prepared campaign battle without upgrades. Reproduce using the workflow at the named revision. Capture artifacts have a 14-day retention period.
- Run both Assault and Hunt for Knight, Ranger, Mage, Knight with Mage (duo), Ranger with Mage (scouts), Knight with Ranger (line), Knight with Ranger and Mage (trio), Ranger and Jack (pet), and Ranger with Knight, Mage and Jack (pack). Compare versions within the same party, plan, arena and deployment. Renderer and deployment vary together across the two runs.
- The tests exercise isolated campaign battles. They do not cover every deployment a player can drag into place, progression, all seeds, Windows rendering or sound playback. The longest remaining overlap was 17 consecutive samples (roughly 0.85 s) at Ossuary Gate on primary deployment, Assault, Ranger leading the full group with Jack. The share for that case fell from 30.33% to 5.27%. Recheck this specific contact before retuning the pet contour.
