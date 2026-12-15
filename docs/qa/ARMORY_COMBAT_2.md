# Armory combat 2.0 · Campaign and K

2026-12-15 · [Replay driver d607694a](https://github.com/zampolit73/Misdeal/commit/d607694ae41e5537e105b965cc9eec61ad7b2cfe) · [Both recording jobs](https://github.com/zampolit73/Misdeal/actions/runs/49482794699) · [All 52 pairs](armory_combat_2_results.csv) · [K details](ARMORY_COMBAT_1_9.md)

The registered campaign and the accumulated K experiment were run on separate, unmodified game checkouts. The comparison driver lives on `qa/armory-combat-1`. This pass has no F5 edits or approval for promotion.

## Recommendation for review

1. Prioritize the spacing of the fighters, contact poses, distinct reactions and the skippable finish. In the four pairs with identical simulation and event traces, covered costume samples fell from **8.88% to 1.29%**. The campaign registered 281 actor frames with at least half the costume hidden. K registered zero. These are separate comparisons with the existing live forge and original characters in both builds.
2. Consider the Armorer interrupt separately. When the trio targeted the Armorer in the center, the Ranger interrupted the first warning, preventing a hit on two heroes. The later swing never took place. The Mage survived. In the lower formation, ordinary assault already triggered the interrupt and usually cost less than the focus order. Keep targeting a choice. Make the first warning's dependency on the Armorer clear in preparation before considering adoption.
3. Preserve the campaign's card, registered roles, formation state, achievement tracking, final HP accounting, reward save, retry, loss UI and return path. K uses an isolated result panel and temporary orders. Its T and B shortcuts belong to QA. The current projected floor also depends on the trial's hazard drawing. A presentation-only port needs the live 110° sector projected on the same floor without importing the interrupt logic. Rerun matched simulation, single-card replay, victory, defeat, reward and resume checks before promotion.

## Two different comparisons

**Unchanged combat.** One Knight, center, first target Armorer. At frame 284 the Knight and other fighters obscure 1,020 of 1,356 sampled points on the Empty Armor in the campaign, compared with 344 of 1,356 in K. The same 683 ticks, 88 ordered events, three swings and 122.56 HP loss occur in both. The last damage lands on frame 683. The campaign shows victory immediately. K waits 42 display frames, with the simulation stopped. The presentation test does not isolate the contribution of each individual animation.

**New rule.** Knight, Ranger and Mage, center. Compare ordinary assault to giving only the Ranger a first target of Armorer. In the focus pair the first 248 ticks match. The hit on frame 249 interrupts the first warning in K. In the campaign the first swing hits on frame 257 and costs 75.6 HP. The second costs another 102 HP on frame 419 and the Mage falls. K loses 31.8 HP in total, the campaign loses 209.4. Both fights are wins. With ordinary assault neither build interrupts and both lose 69.6 HP.

Frames are one-based from the start input and include the intro. HP loss sums heroes' starting HP minus final unit HP before campaign healing. A hero who falls in a replay is counted at zero HP. This does not establish permanent companion loss.

## Eight matched pairs at 60 Hz

| Heroes | Formation | Plan | HP lost in campaign | HP lost in K | Resolved swings | First interruption in K | Covered pixels |
|---|---|---|---:|---:|---:|---:|---:|
| Knight | Center | Assault | 74.72 | 74.72 | 1 → 1 | — | 6.84% → 1.43% |
| Knight | Center | Focus | 122.56 | 122.56 | 3 → 3 | — | 11.67% → 1.74% |
| Knight | Lower | Assault | 74.56 | 74.56 | 1 → 1 | — | 8.96% → 1.23% |
| Knight | Lower | Focus | 111.52 | 81.28 | 2 → 1 | 258 | 8.56% → 1.36% |
| Trio | Center | Assault | 69.60 | 69.60 | 1 → 1 | — | 8.17% → 0.86% |
| Trio | Center | Focus | 209.40 | 31.80 | 2 → 0 | 249 | 10.92% → 1.06% |
| Trio | Lower | Assault | 61.60 | 23.80 | 1 → 0 | 228 | 10.14% → 1.63% |
| Trio | Lower | Focus | 129.20 | 91.40 | 2 → 1 | 226 | 9.32% → 1.22% |

Each case uses the same initial roster, stats, coordinates, orders, formation and first warning frame. Every pair without interruption matched all sampled fields across 2,439 ticks and 384 combat and audio events in total. In every other pair the first differing tick was the interrupt. No claims about campaign win rates follow from these staged encounters.

Across all eight pairs, 1,858,625 of 19,903,422 opaque live costume samples were covered in the campaign (9.34%) and 257,993 of 19,787,782 in K (1.30%). The audit takes one sample per 2×2 block with alpha at least 0.5, using sprite transforms and depth order during active combat. It excludes labels, VFX, the opening, dead units and the result overlay. It cannot measure player comprehension. Local and CI ticks and events matched. Some K runs had up to 62 samples' difference in total opaque area, with the same covered counts. The table uses CI values.

## Sensitivity to attack timing

The four trio pairs were also tested with eleven other combat seeds in the local QA checkout. These additional 44 headless pairs use the registered scene on that checkout. They are separate from the eight pairs on the pinned game revisions. The local 713 control matched the pinned simulation. The seed changes immediately before the start input, leaving the fixture and formation unchanged. It can affect any subsequent combat RNG. No costume measurements were needed for the extra runs.

| K formation | Seeds | Mean loss on assault | Mean loss on focus | Lower loss |
|---|---:|---:|---:|---|
| Center | 710–721 | 69.6 HP | 31.8 HP | Focus 12/12 |
| Lower | 710–721 | 27.0 HP | 76.9 HP | Assault 11/12 |

In the lower formation both plans interrupted the first swing in all 12 cases. Seed 715 was the exception for party loss, 16.0 on focus and 31.6 on assault. In the center the Mage fell in all 12 registered focus replays and survived all 12 K focus replays. These are repeated scenarios with a fixed party, build and deployment.

## Recording and reproduction

- [Campaign 5d8ae34b](https://github.com/zampolit73/Misdeal/tree/5d8ae34bd183dc1e849188d940850afa1c88e883) · artifact 16850549942 · 22 verified files · 1,984 checks. The registered slot III fixture starts from a synthetic two-card prefix inside a disposable QA profile. It uses the real table button, `scenes/battle/cursed_armory/battle.tscn` and the campaign reward checkpoint. The later main revision 4c5f4d67 changed two Act II sheets and supporting records only.
- [K 33db41f6](https://github.com/zampolit73/Misdeal/tree/33db41f6f453165d4fbd6ecedafc1c81b59ebb43) · artifact 16851579274 · 19 verified files · 1,935 checks. The driver launches `combat19:armory_k` through the hub. The trial leaves progression untouched.
- Both jobs use Godot 4.7.2, Linux, fixed 60 Hz. Center solo focus, trio assault and trio focus use the native compatibility renderer at 1280×720. Five other cases per build run headless. There are six recordings, 3,708 frames including the intro and 72 post-result frames per clip. Neither a physical phone nor the Windows game was tested.
- The comparison workflow can be dispatched on the QA branch. It reads two pinned revisions and an external driver. The recordings are retained in Actions for 14 days. The CSV preserves the paired figures. For a local headless replay after import, set the driver path to the external file on the QA branch and run inside the corresponding game checkout. Supported arguments are `main` or `k`, `solo` or `trio`, `focus` or `assault` and formation `0` or `1`.

```bash
XDG_DATA_HOME=$(mktemp -d /tmp/misdeal-armory20-XXXXXXXX) godot --headless --path . --fixed-fps 60 --script "$DRIVER" -- main trio focus 0
```

For the supplementary timing check, use an external copy of the driver and change only the standalone `seed(713)` immediately before `start.pressed.emit()` for seeds 710–721. Keep the hub session seed at 713. The local timing probe also omitted the optional overlap sampling. This comparison resets combat RNG at the same point on both sides. Earlier QA replays that seeded before launching the scene can have different timings.

All eight registered traces reported a Godot ObjectDB warning on shutdown. A verbose local probe listed RefCounted instances. The existing registered offer smoke also warns on exit. The cause has not been established. Neither capture job logged script errors or failed checks. The development license inventory retained the earlier three shader findings for the mill and Travel. No art, shaders, sound assets or dependencies were imported.

## Owner review files

- `Misdeal_Armory_20.mp4` · 34.2 seconds · 1080×1800 · 30 fps. The campaign is above K. Timed HP counters come from damage events. The Knight starts at 0 s, the enlarged overlap at 11.80 s, trio assault at 13.80 s, trio focus at 22.27 s and the half-speed replay at 30.80 s. Normal speed uses K audio. The freeze frame and slow replay are silent. SHA-256 `11c869adfd7669574627faac54f399bf9f0ad6a0b1260dcb6b27ce1cc7c62efa`.
- `Misdeal_Armory_20_Frames.html` · offline comparison of all six original 60 fps video streams. Choose either audio track, a single view or both, step frame by frame, zoom or jump to an event. The shorter recording holds its last frame. Tested in Chromium at desktop and phone viewport sizes. SHA-256 `a90d3720f17d14395a9b849a929cf8e9303ba05b99050d82e18aa2df1749f66a`.

Audio was recorded separately from the Godot master bus on the corresponding local replay. Every accepted take matched the pinned simulation and event traces. There were no discarded audio samples. The maximum non-step cue residual after alignment was below 45 ms.
