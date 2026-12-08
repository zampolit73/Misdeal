# Last Battery 6.21 — Travel V5 exact frame bounds

2026-12-08 · draft #163 · baseline 392e722. [Receipts](qa/combat_diversity_621/evidence.json). Godot 4.7.2. No new art, balance, save, deck or scene-loader change.

## Fix and bounded contract

Travel V5 previously resolved each current Texture2D's logical Image and alpha used rectangle on every seek for feet, reflections and sinking actors. Reuse the original exact rectangle by texture identity inside each configured cinematic. Clear the cache at configure entry, including invalid inputs; no global cache or persistent lifetime. The authored textures are immutable during playback. All eight families use this helper (Forge, Merchant, Road, Camp, Relic, Ritual, Final, Rescue); other image processing and legacy/Act II ad-hoc films unchanged. No approximated bounding box or frame skipping.

A paired driver overrides only the helper with the previous direct read for the reference arm, running the same nine actual films, trio and Jack, three 397-seek samples per arm; verifies 81 exact sampled states including reseek, camera, actor coordinates, scale, flip, visibility, color, z and frame-pixel hash. Local headless medians:

| Film | Direct 397 seeks, ms | Cached, ms |
|---|---:|---:|
| Curse Forge | 34.023 | 9.160 |
| Candle Seller | 35.550 | 9.977 |
| Lost Purse | 119.461 | 13.694 |
| Whispering Well | 113.817 | 14.396 |
| Ash Rest | 126.099 | 17.768 |
| Wizard Tithe | 232.697 | 22.668 |
| Echo Crypt | 233.118 | 25.755 |
| Unsent Letters | 227.605 | 22.421 |
| Black Altar | 116.923 | 22.087 |

All state dictionaries identical; CPU seek time shrank 72–90% (rounded). Separate original-revision before/after pilot also preserved sampled state. These are CPU seek timings, **not rendered FPS**. Local GUT 2/2 (470 assertions) checks exact logical rectangle per texture, clear on rejected configure, reuse and real repeated seeks. Eight existing complete Travel smokes: 706 contexts, 105,322 checks, 0 failures, 8 exit 0, no engine diagnostics. New exact paired X11 workflow also runs GUT and natural Mage VIII route; not yet executed locally (no native display).

## Real campaign regression

Actual boot natural headless unchanged full terminal dictionaries (105 checks per two-case arm, 2 wins each, reward and Continue), clean exits. Same seed/policy, no loader changes:

| Route | Whole process maximum before → after | Process p95 | Peak RSS KiB | Wall time |
|---|---:|---:|---:|---:|
| Knight 29602 VI | 418.029 → 397.455 ms | 1.543 → 1.113 ms | 379132 → 379240 | 12.006 → 11.259 s |
| Mage 29604 VIII | 430.909 → 389.156 ms | 1.237 → 1.039 ms | 420644 → 419880 | 12.657 → 11.508 s |

Small-sample timings, not target hardware. Both full-frame gates still fail; largest outgoing intervals in Event. Do not promote loader on that basis.

## Independent remote rechecks

- Exact 6.19 [48068588316](https://github.com/zampolit73/Misdeal/actions/runs/48068588316), all five jobs success. Raw native win/loss canonical 16172945944 / 16174976988 (44 checks, 11 physical presses, 14 original stage PNGs including warning/discharge, reward/table Continue and resumed defeat). Natural X11 Knight VI / Mage VIII 16175482585 / 16175935286 both wins, 136 checks/13 actual presses, reward and Continue; 180 checks, 24 presses combined, no engine diagnostics. Prior exact headless 46/46 GUT, 80/80 stage already verified. Natural software max frame ~1.085/1.171s; peak RSS 703508/737564 KiB. Pixel stage presence, not a new human visual sign-off.
- Exact 6.20 [48071094410](https://github.com/zampolit73/Misdeal/actions/runs/48071094410), raw 16174114038 verified headless 47/47 (1342), four canonical cases 80/80 strict; native jobs pending at checkpoint.
- Exact 6.18 [48065538942](https://github.com/zampolit73/Misdeal/actions/runs/48065538942), eight of twelve completed native jobs independently rechecked. Mage VIII legacy/single/boot win: legacy 138 retained objects, single/boot clean; maxima 1.204/1.206/1.102s, RSS 849268/751804/742524 KiB. Knight reject legacy retains 120 objects; both warmed alternatives clean. Boot Knight VI wins clean; legacy Ranger no-offer diagnostics remain. All full-frame gates fail; five warmed processes clean, three legacy diagnostic receipts preserved. Workflow semantic success is not strict lifetime PASS.
- All 13 raw archive SHA/revision receipts are recorded. #162 independently verified official 30/30 clean (12 wins, 435 checks/78 presses) previously; drafts remain held.

## Handoff

Preserve B arena, A roles and ×1.35. **Arena encounter implementation and staged/natural candidate functional gates passed**; no need to redesign art/mechanics without concrete defect. F6 exact `diversity610:battery_registered_table`. The independent dedicated card art still requires owner acceptance. Main 46 cards, stacked draft 47; Battery in CARD_PATHS only, off ordinary list. Production admission requires separate owner/rights and safe ordinary loader performance/lifetime gate. Local rights inventory still blocked by absent pinned historical ancestry in shallow checkout (not rights clearance).

Next: review exact 6.20/6.21 native results; measure synchronous cold Travel overlay PackedScene load/construction in scene_router before experimenting with that boundary. Treat remaining global transition latency separately from arena content acceptance. Keep strict warning gates and existing QA-only boot scope.
