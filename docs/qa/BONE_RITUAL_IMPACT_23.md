# Bone Ritual 2.3 · enemy impact preview

**Combat 2.3 / 2026-12-15** Campaign rollout supersedes the preview restriction below. Godot 4.7.2 headless ran 32 prepared campaign battles without QAHubSession and 32 regular F6 controls. All 38,642 simulation samples, 7,511 events, outcomes and party HP losses matched the controls. Rounded display positions also matched the prior 2.3 traces in every sample. Six impact tests passed, including a negative control for Bone Patrol. This checks battle entry, planning, combat and settled results, not a full table run.

Reproduce from the project root with a fresh disposable profile per invocation. Replace campaign with main for the original F6 presentation, impact for the F6 2.3 comparison, or live for 2.2.1.

```sh
XDG_DATA_HOME=$(mktemp -d /tmp/misdeal-ritual-XXXXXXXX) godot --headless --fixed-fps 60 --audio-driver Dummy --script scripts/dev/ritual_replay.gd -- campaign trio assault
```

Open `scenes/dev/qa_hub.tscn` with F6. Search for `combat23` and compare with [combat22 (2.2.1)](BONE_RITUAL_CONTACTS_221.md). F9 repeats, F10 exits. Switch to the ordinary ritual and back to verify isolation. F5 remains unchanged pending review.

## What to watch

- In Knight assault, compare the first raider hit at tick 197 and the armored sentinel at 507. Both take 34.2 damage. Their peak visual shifts are 14 and 5 px, respectively.
- Check the bellkeeper at Ranger tick 710. At Mage tick 185 the two targets move 14 and 9 px. Secondary strength is scaled by 0.65. Existing spell crystals remain visible.
- Watch successive contacts at normal speed with the trio. A new impulse replaces the previous one. Only confirmed positive party damage triggers a response. Fatal hits retain the fall.
- Recoil is bounded by room and capped at 14 px (6 for the sentinel). Recovery finishes within 0.32 s (0.22 for armor). Bone fragments, directional metal sparks and foot scuffs stay local. No screen shake, rescaling or new combat decisions.

## Evidence

[32 fixture results](bone_ritual_impact_23.csv) compare eight party configurations across four plans against 2.2.1. At 60 Hz all 38,642 simulation samples and 7,511 events matched, including targets, damage, audio cues, results and party HP loss. There were 432 positive enemy damage events.

The maximum projected origin distance across 775 melee starts fell from 102.96 to 99.50 px. Starts above 100 px fell from one to zero. Living actor samples at least half obscured fell from eight to zero. Total covered silhouette area fell from 1.25% to 1.19%. Partial overlaps remain. Display differences in the CSV include crossing corrections, which can also shift allies in duo-assault and pack-defense. They do not measure recoil alone.

[Native capture run](https://github.com/zampolit73/Misdeal/actions/runs/49549317519) used b2a6502c and preview 39bc0b25 before final spacing adjustments. Both jobs passed, with 28 manifest entries verified. Eight traces per version matched their respective local runs. All five selected clip windows matched final projected positions. The comparison uses cropped native frames and locally captured game audio, with the first four clips at one-third speed and the trio at full speed. Keep the capture workflow on its QA branch.

Godot 4.7.2 headless route smoke passed 1,558/1,558. The existing Act II burning hay shader emitted two custom sampler errors. Replay isolation passed across eight starts. The five impact tests cover response behavior and isolation.

GUT passed 541 distinct tests across 101 scripts in batches. The first process was interrupted after an upstream Warden asset update during the run. Reran the Warden suite and the remaining five scripts together (57/57).
