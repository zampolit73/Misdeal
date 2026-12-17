# Travel 2.37 · Third offer and healing previews

Act II healing choices now show the party total after applying each hero's health cap. The inspection text lists each hero's gain. A healthy party sees «Отряд здоров». Availability, prices, flags and recovery rules are unchanged. The village rations outcome persists in history and facts. It has no authored treatment discount. The carter favor discount remains a review-only option.

## Reproduction

On 6b5e0d9, continue the disposable boosted party from Night Collectors with 46 gold and 100.8/144, 97/108, 67.2/96 HP. Split the same slot before picking card III. Block a write using a directory at the temporary save path, remove it and retry. On each treatment branch confirm twice. Check the slot again from a new process.

| Branch | Gold | Knight / Ranger / Mage HP | Observed result |
| --- | ---: | --- | --- |
| Borrowed Bed · rest | 37 | 120.8 / 108 / 87.2 | +51 total, exit during travel |
| Borrowed Bed · help | 46 | 108.8 / 105 / 75.2 | +24 total, carter_helped, automatic travel finish |
| Mill Channel | 55 | 136.8 / 108 / 75.2 | Real autobattle, retry victory save, +9 once |

All three paths returned to Two Uniforms and Fisher Smokehouse with three history entries, mill_repaired and village_rations. Interrupted travel resumed at the committed offer. The driver used fixed 60 FPS and headless frame signals. Some abrupt driver exits reported live resources. No Windows, screenshot or balance evaluation.

## Automated checks

Godot 4.7.2 Linux headless. The old choice suite had 30 stale price assertions following 2.35. Updated price, discount and shortfall expectations and added fractional, full and mixed health checks. The card suite passed 2,067/2,067 across 24 events and 63 decisions. Batch 2 travel passed 446/446 across 27 cases, including healing previews for one to three heroes. Releasing SoundDirector before test exit cleared the lingering deal sound in this suite. Campaign saves passed 391/391.
