# Act II · Retarget V32 · 2026-12-17

V32 restored the two missed sprite contacts in the wounded Mage fixture while retaining all 606 logged melee contacts across 132 paired battles. Peak displacement during AI redirects stayed at V31 levels.

Both standard seeds produced zero redirects. The wounded setup produced three AI redirects per rate. The diagonal step restores the last Knight strike on Sack under Canvas at 60 and 120 Hz. Aggregate displacement variation during these AI redirects grew slightly (up to 8.7%). In the separate forced fixtures the maximum step fell at all three rates but the 30 Hz 95th percentile rose from 6.019 to 7.141 px. Review in motion before promotion.

[Code](https://github.com/zampolit73/Misdeal/commit/fc04bee2f7c3d7885ee18056dffc3b6add816b42) · [Actions](https://github.com/zampolit73/Misdeal/actions/runs/50103697297) · [Logs](https://github.com/zampolit73/Misdeal/actions/runs/50103697297/artifacts/17139233118) (7 days).

Godot 4.7.2 Linux headless, comparing [V31](../v31/README.md) with V32. Run python check32.py . from this directory. The F6 scene is res://scenes/dev/act2_retarget_v32.tscn. The wounded and forced fixtures are only in the automated review. No native capture, Windows or campaign verification for V32.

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
