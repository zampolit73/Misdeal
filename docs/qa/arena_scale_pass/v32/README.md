# Act II · Retarget V32 · 2026-12-17

**Granary QA · 2026-12-19** [218f0b2c](https://github.com/zampolit73/Misdeal/actions/runs/50470981062). Native 1280×720, 60 fps. Earlier wounded footage duplicated healthy pixels because setting HP left the bar full. Capture now syncs the bar. Mage actual/HUD 96/96 vs 1/1 on both hits (frames 216 and 304, 13 damage to Ranger each). Frame 216 shield rim appears just above Ranger despite body contact. Frame 304 reads as shield contact. Do not count silhouette intersection as verified shield impact.

**V32 QA · 2026-12-18** [Blade recovery 0bfb10e7](https://github.com/zampolit73/Misdeal/actions/runs/50308500892). Blade samples vs shield alpha: 87/87, 90/90, 87/87 at 30/60/120 Hz (13 initial misses). Native 720p60 MK 4/4, RK 4/4, RKM 3/3. Sustained Ranger lift introduced 88 ally overlaps in MKR. Limiting lift to the incoming counterstrike removed all 88 and retained enemy contact.

**V32 QA · 2026-12-18** [Blade review 3730459c](https://github.com/zampolit73/Misdeal/actions/runs/50266412614). Standard full-health 1280×720 60 Hz native RKM and MK. D412 Knight attack cell 3 now pivots the blade from the glove on shield strikes. Both 600+ frame pairs passed checksums. Compared V32 before 3fef7502 and after 3730459c. All seven damage frames visually checked. Sampled shared opaque sword and shield-unit pixels along the blade centerline at damage. RKM frame / extra rotation / shared samples: 228/52°/4, 296/32°/3, 355/16°/4. MK: 168/0°/14, 230/0°/10, 290/24°/8, 355/8°/3. These samples test the target sprite, not a shield-only mask. Original damage, positions, timing and target logs match except new BLADE entries. All three roster logs byte-identical to 0684b15a. The 893 melee check still measures whole-sprite overlap. Do not extrapolate the seven blade checks. Next inspect blade recovery into idle and extend weapon-specific coverage beyond these orders.

## Visual review of RKM and MK · 2026-12-18

[Run 50264243726](https://github.com/zampolit73/Misdeal/actions/runs/50264243726) at 3fef7502, Linux Godot 4.7.2 GL, 1280×720 fixed 60 Hz. Standard seed, formation 0, full HP, direct paired harness. Both MK and RKM lossless pairs verified by SHA-256. All twelve V32 Knight damage frames reviewed, plus adjacent frames around the two selected strikes. Hold promotion.

- RKM (Ranger, Knight, Mage), 660 frames per side. Friendly Knight/Mage overlaps dropped from 25 samples to zero. At frame 296 (4.167 s combat time) the Knight is projected 21 px higher and the sword now passes above the helmet. Frame 228 (3.033 s) also shows a clear gap. Preserve the separation but correct the attack pose.
- MK (Mage, Knight), 893 frames per side. Third strike at frame 290 (4.067 s) reduces the gap but the blade still clears the helmet at damage. The actors overlap near their lower silhouettes.
- The previous 893/893 result is whole-sprite intersection at diagnostic damage, not proof of blade contact. Compare weapon pixels to target ink during the swing in future work. Check RKM 228, 296 and 355, MK 290. Preserve ranged units, damage, target order and timing.

## Granary roster coverage · 2026-12-18

[Run 50262630010](https://github.com/zampolit73/Misdeal/actions/runs/50262630010) · [revision 0684b15a](https://github.com/zampolit73/Misdeal/commit/0684b15a7f4daab1be6c09debb5075e504647df4) · [roster traces](https://github.com/zampolit73/Misdeal/actions/runs/50262630010/artifacts/17211905965)

Godot 4.7.2 Linux headless. Run scripts/dev/act2_retarget_review_v32.gd with --fixed-fps 30, 60 and 120 and user argument -- rosters. Formation 0. K Knight, R Ranger, M Mage. First letter is protagonist, others are recruitment order. All 15 orders run with seeds 283 and 941. All 11 containing Mage also start a third trial with Mage at 1 HP. V31 and V32 snapshots matched for 103640 ticks across 123 pairs. The additional native checks at 960×540 and 1280×720 cover the wounded KRM fixture only.

| Order | Pairs | V32 melee | V31 misses | V32 misses | V31 caption issues | V32 caption issues | V31 hero overlaps | V32 hero overlaps |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| K | 6 | 78 | 0 | 0 | 0 | 0 | 0 | 0 |
| M | 9 | 15 | 0 | 0 | 0 | 0 | 0 | 0 |
| R | 6 | 6 | 0 | 0 | 0 | 0 | 0 | 0 |
| KM | 9 | 91 | 1 | 0 | 150 | 0 | 0 | 0 |
| KR | 6 | 42 | 0 | 0 | 1 | 0 | 0 | 0 |
| MK | 9 | 99 | 7 | 0 | 0 | 0 | 0 | 0 |
| MR | 9 | 21 | 0 | 0 | 702 | 0 | 0 | 0 |
| RK | 6 | 66 | 6 | 0 | 0 | 0 | 0 | 0 |
| RM | 9 | 24 | 0 | 0 | 1114 | 0 | 0 | 0 |
| KMR | 9 | 54 | 0 | 0 | 140 | 0 | 0 | 0 |
| KRM | 9 | 54 | 0 | 0 | 256 | 0 | 0 | 0 |
| MKR | 9 | 63 | 0 | 0 | 1388 | 0 | 0 | 0 |
| MRK | 9 | 99 | 3 | 0 | 0 | 0 | 0 | 0 |
| RKM | 9 | 82 | 5 | 0 | 681 | 0 | 124 | 0 |
| RMK | 9 | 99 | 0 | 0 | 0 | 0 | 0 | 0 |
| Total | 123 | 893 | 22 | 0 | 4432 | 0 | 124 | 0 |

Misses count melee damage events without a visible sprite intersection. Caption issues and friendly silhouette overlaps count pair observations per simulation tick, so one persistent overlap contributes many samples. All V31 caption issues above involved fallen actors. This is automated geometry coverage, not an aesthetic verdict. The V32 preview reserves fallen silhouettes and adjusts the projected approach to the shield and medic. The forward Mage correction fixed the residual RKM crossing. No balance or campaign change.

Trace SHA-256

```
82e3fae822e2b28070bcb3fcc5f8b293731bbeaf52cbc30053b5b842c34f327d  rosters-120.log
8ad743268e6154d4579f1d8059ecec1e4f1a6b9e94198c75f7f84529d880712e  rosters-30.log
bf31575a3fc3fb864cdf78ef0126649ea89ea0b8b0c225e279269425383306aa  rosters-60.log
```

**V32 QA · 2026-12-18** [Granary captions 850e6b19](https://github.com/zampolit73/Misdeal/actions/runs/50257259805). Godot 4.7.2 Linux native paired F6, 60 Hz at 960×540 and 1280×720. Shield label rectangle vs Mage source pixels alpha ≥0.5 during visible fall, including the faded pose. V31 31/82 overlaps, V32 0/82 at each size. Direct return 712056a6 failed with eight intersections. The final 320 ms path descends first and then moves under the ring. Peak return step from frame 121 decreased from 114.02 (ec32fd0c) to 9.79 design px. Compact RGB changed only on frames 68–139 vs f3c4569a. Both clips per size verified by SHA-256. 25 attack slots/targets matched. All 132 headless pairs passed with unchanged traces.

**V32 QA · 2026-12-18** [Granary footwork f3c4569a](https://github.com/zampolit73/Misdeal/actions/runs/50253243896). 960×540 fixed 60 Hz Godot 4.7.2. Baseline ba483a9d vs f3c4569a, side 1, 168 Ranger label samples from 2.75 to 5.55s. Euclidean delta on projected label origin ×0.75, >10 px transitions 22 → 0, maximum 269.64 → 4.12 px. V26 allocator now reserves the slot before HP when free. C3 walk poses on projected travel only, skip hit and live release. Native frames around 92 show changed stance, not a measurement of foot lock. 25 attack pairs matched and three traces identical to dfd1e6db. SHA-256 passed for both clips.

**V32 QA · 2026-12-18** [Ranger clearance dfd1e6db](https://github.com/zampolit73/Misdeal/actions/runs/50249306771). Baseline 919741b5 side 1 versus dfd1e6db side 1. First pass d0508dae let a distant ready medic suppress clearance. Now use approach distance and cooldown for release. Linux GL 1280×720 60 Hz. Both capture logs and all three traces byte-identical to baseline. 25 attacks, redirect at 2.917 s and finish at 11.117 s. Decoded RGB differences confined to frames 89–223 of 600. At frame 100 the Ranger shifts 38 px left. Frames 100 and 130 show clear separation, frame 160 bow touches shield, 194–201 shield strike still connects. Visual offset only, no bespoke foot animation. Verify label motion and sliding at 960 next.

**V32 QA · 2026-12-18** [Granary 919741b5](https://github.com/zampolit73/Misdeal/actions/runs/50246577026). Linux Godot 4.7.2 1280×720 60 Hz. Both 600-frame clips passed SHA-256. Shield switched Mage to Ranger at 2.917s (frame 72). Knight at 2.383s belongs to forced test only, first run 26ac7d95 stopped on incorrect expectation. All 25 attack slots and roles match. Both end at 11.117s. RGB identical for frames 0–563, differences only at 564–599 around victory. No movement improvement here. Inspect frames 100–185 for shield/sword overlap with Ranger. Capture now drives paired F6 by default. Append canvas after output directory for original fixture.

## Rendered review · 2026-12-18

[Push run 50125768787](https://github.com/zampolit73/Misdeal/actions/runs/50125768787) at 3444ef90, Godot 4.7.2 Linux GL compatibility, 1280×720, fixed 60 Hz. Both lossless files passed frames.sha256. Capture harness, wounded trio on Sack under Canvas. Both clips contain 129 frames (zero-based). Shield switches Mage → Knight at 4.517 s. Knight lands the last hit at 5.267 s in both trials. On frame 92 V31 already shows Victory. V32 shows blade contact, −7 and the shield collapsing without floating HP labels. Victory first appears at frame 112, 20 frames later. Checked the title region across both clips and reviewed the hit and fall visually. No timing change to combat. check32.py passed on the same artifact's 132 pairs.

This run predates the paired menu. It validates the isolated battle renderer only. Next verify the F6 picker itself and inspect the granary before any promotion. The V32 finish delay only applies to isolated review.

V32 restored the two missed sprite contacts in the wounded Mage fixture while retaining all 606 logged melee contacts across 132 paired battles. Peak displacement during AI redirects stayed at V31 levels.

Both standard seeds produced zero redirects. The wounded setup produced three AI redirects per rate. The diagonal step restores the last Knight strike on Sack under Canvas at 60 and 120 Hz. Aggregate displacement variation during these AI redirects grew slightly (up to 8.7%). In the separate forced fixtures the maximum step fell at all three rates but the 30 Hz 95th percentile rose from 6.019 to 7.141 px. Review in motion before promotion.

[Code](https://github.com/zampolit73/Misdeal/commit/fc04bee2f7c3d7885ee18056dffc3b6add816b42) · [Actions](https://github.com/zampolit73/Misdeal/actions/runs/50103697297) · [Logs](https://github.com/zampolit73/Misdeal/actions/runs/50103697297/artifacts/17139233118) (7 days).

Godot 4.7.2 Linux headless, comparing [V31](../v31/README.md) with V32. Run python check32.py . from this directory. The F6 scene is res://scenes/dev/act2_retarget_v32.tscn. The wounded and forced fixtures are only in the automated review. This earlier headless run did not cover rendering, Windows or campaign play.

Each rate includes 18 standard pairs, 18 alternate pairs (seed reset to 941 after party setup), six pairs starting with Mage HP set to one at the first snapshot and two forced redirects. Standard seed 283. Both versions use the same test state. Per-tick simulation snapshots include target slots, health, position and attack clocks. Contact uses opaque sprite overlap on damage, not a blade mask. Each V32 melee hit must overlap.

Step and delta are in pixels over 0.30 s of active ticks after a new nonempty target replaces the previous nonempty target. Delta measures change in displacement vectors. Compare within each frequency. No observed switch crossed an empty slot.

    30 44 pairs 12054 ticks
    standard 79 contacts 0 V31 misses, V32 misses 0 0 changes 0 after gap
    alternate 82 contacts 0 V31 misses, V32 misses 0 0 changes 0 after gap
    wounded 38 contacts 0 V31 misses, V32 misses 0 3 changes 0 after gap
    V31 27 step p95/max 11.841 12.005 delta p95/max 4.147 5.022 total 37.34
    V32 27 step p95/max 11.841 12.005 delta p95/max 3.768 5.022 total 38.52
    forced 5 contacts 0 V31 misses, V32 misses 0 2 changes 0 after gap
    V31 20 step p95/max 6.019 13.651 delta p95/max 13.162 16.55 total 65.43
    V32 20 step p95/max 7.141 8.105 delta p95/max 9.72 9.951 total 60.79
    60 44 pairs 23497 ticks
    standard 78 contacts 0 V31 misses, V32 misses 0 0 changes 0 after gap
    alternate 81 contacts 0 V31 misses, V32 misses 0 0 changes 0 after gap
    wounded 38 contacts 1 V31 misses, V32 misses 0 3 changes 0 after gap
    V31 53 step p95/max 6.166 7.133 delta p95/max 1.602 3.991 total 27.94
    V32 53 step p95/max 6.166 7.133 delta p95/max 1.602 3.991 total 28.83
    forced 5 contacts 0 V31 misses, V32 misses 0 2 changes 0 after gap
    V31 38 step p95/max 5.939 7.133 delta p95/max 7.775 8.442 total 42.37
    V32 38 step p95/max 4.244 4.456 delta p95/max 4.472 4.842 total 38.59
    120 44 pairs 46821 ticks
    standard 78 contacts 0 V31 misses, V32 misses 0 0 changes 0 after gap
    alternate 79 contacts 0 V31 misses, V32 misses 0 0 changes 0 after gap
    wounded 38 contacts 1 V31 misses, V32 misses 0 3 changes 0 after gap
    V31 104 step p95/max 3.567 3.567 delta p95/max 0.439 1.496 total 15.87
    V32 104 step p95/max 3.567 3.567 delta p95/max 0.43 1.496 total 17.25
    forced 5 contacts 0 V31 misses, V32 misses 0 2 changes 0 after gap
    V31 73 step p95/max 2.766 3.567 delta p95/max 2.678 4.282 total 22.8
    V32 73 step p95/max 2.081 2.172 delta p95/max 1.81 2.475 total 20.56
