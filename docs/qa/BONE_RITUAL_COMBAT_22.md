# Combat 2.2 · Bone Ritual in F6

2026-12-15 · [The eight pairs](bone_ritual_combat_22.csv) · [Godot recordings and traces](https://github.com/zampolit73/Misdeal/actions/runs/49531062577) · [Recording source](https://github.com/zampolit73/Misdeal/tree/b003c6b612e8f2142a5faed77bc5c016d9ce45fd)

## How to review

Open `scenes/dev/qa_hub.tscn` in Godot 4.7.2 and run the current scene with F6. Select Act I and БОЙ or use all groups. Search for `combat22` and launch **КОСТЯНОЙ РИТУАЛ · БОЙ 2.2**. Use F9 to replay and F10 to return. Searching for `bone_ritual` also shows the regular card. The campaign and the regular F6 card keep their original presentation. No player approval for campaign use is recorded here.

| Team in slot order | Plan | What to watch in the seeded replay |
| --- | --- | --- |
| Knight, Ranger, Mage | Охота на поддержку | Three raiders hit the Ranger on ticks 334, 339 and 347. Each hit costs 10 HP. Follow the lower raider through the group. |
| Mage | Общий натиск | The first cast on tick 185 takes 45.6 and 22.8 HP from two different raiders. The game rounds its floating numbers. Larger and smaller violet facets mark those two contacts. |
| Knight, Ranger, Mage | Общий натиск | On tick 565 the Bellkeeper restores 18 HP to the Sentinel. The Knight deals 21.6 damage seven ticks later. Watch the green pulse and the ring at the recipient's feet. |

The first team loses with Hunt and wins with Assault in this fixture. The same results occur with the original presentation. The sample does not establish overall balance or a best plan.

## Implementation boundary

Only `combat22:bone_ritual` in QAHubSession can mount `RitualStage` for this encounter on main. The stage gives the raiders distinct approaches, adjusts spacing again after simultaneous melee steps and follows the existing poses with health bars, labels, floating values and the pet contour. It submits rendering transforms before draw. Unit coordinates, orders, target choice, event timing, support, damage, rewards and saves remain under the existing battle code. A hit or heal effect requires a positive diagnostic event. No new imported art, sound or random draws.

## Evidence

- The [recording workflow](https://github.com/zampolit73/Misdeal/actions/runs/49531062577) ran the original card at `5a6ff6a6` and the experimental branch at `b003c6b6`. The branch mounted the stage on its standard Bone Ritual scene for capture. **Do not merge that branch** to promote this preview. Main uses the separate QA route and the same stage code. Both Linux jobs passed. Six native Godot recordings at 1280 × 720 and 60 fps cover the three rows above. The other five pairs ran headless. All 26 checksums verified. CI artifacts have 14-day retention.
- The integrated F6 pair ran locally on top of `97e6f59d`. The state digests and ordered events matched across versions on all 7,889 ticks and 1,680 attack, damage, heal and audio events. Each route also reproduced its corresponding recording run's rounded display positions and alive flags on every tick. The driver checks the settled result for 30 additional frames. The CSV reports party HP loss at the battle result, before any later campaign effects.
- A separate headless navigation check selected the preview, regular card and preview again through the search field, started each twice with F9 and returned via F10. No stage on the regular card. An immediate quit while effects were active initially produced shutdown warnings. With time for audio and effects to finish, both preview and control loops exited cleanly.
- The route smoke test now asserts both catalog IDs and the absence or presence of the stage on each. With the preview it passed 469/469 Act I checks across 48 cards, 29 Travel routes and two fixed Court replays. The short and full runs each reported two remaining objects on immediate shutdown. Verbose repeats with and without the preview exited cleanly. The full two-act run passed 1551/1551 checks. Godot's headless compiler reported two sampler errors on the Act II Burning Hay shader. Loading that material alone reproduced both messages with no battle scene. No Act II shader changes here.
- Local GUT passed 536/536 tests, 113,671 assertions and 25 warnings on the integrated tree. Development inventory passed with 911 registered paths, eight legacy warnings and zero errors. No Windows playthrough, release build or campaign acceptance test.
- Review videos use the Godot frames. Sound came from separate matched Master bus replays with zero dropped samples, aligned to the capture clock. The short edit plays each scene at normal speed and then at half speed with the same crop on each side. The full edit concatenates the three preview fights at 60 fps. No in-game audio was replaced.

## Measurement and limits

For each living visible actor in live combat, sample one point per 2 × 2 block of the scaled, flipped sprite where alpha is at least 0.5. Visit front to back using the displayed depth and draw order. Count costume samples already occupied by a nearer actor. Exclude the intro, result, captions, scenery, VFX and fallen actors. Pool counts across fights. A half-hidden actor-frame means one actor has at least 50% of those samples covered for one tick. These are silhouette estimates, not measurements of the final composite or a player comprehension score.

| Local F6 route | Covered samples | Total samples | Covered share | Half-hidden actor-frames |
| --- | ---: | ---: | ---: | ---: |
| Regular | 3,627,734 | 42,377,299 | 8.56% | 2,282 |
| Combat 2.2 | 784,314 | 42,378,277 | 1.85% | 5 |

Animated texture sampling can vary slightly between runs. The independent CI pair gave the same two shares to two decimals and the same half-hidden counts. Three residual actor-frames occurred in trio Hunt and two in the pack. Four of 168 Knight, Sentinel, raider and Jack attack starts had displayed origins more than 100 px apart. Inspect duo Hunt ticks 337 and 450 and Jack ticks 536 and 607. The longest distance was 110 px. Origin distance alone does not tell whether a painted pose reaches its target.

## Repeat on a Linux development checkout

Import the project first. The driver requires a disposable profile and uses seed 713 for setup and combat start. For each case in the CSV, split the case name into team and plan. The pack fixture starts with Ranger, Knight and Mage and adds recruited Jack. The labels `main` and `live` select the ordinary and experimental F6 rows within the same checkout.

```bash
for route in main live; do
  XDG_DATA_HOME="$(mktemp -d /tmp/misdeal-ritual-XXXXXXXX)" \
    godot --headless --path . --fixed-fps 60 --audio-driver Dummy \
    --script scripts/dev/ritual_replay.gd -- "$route" trio hunt > "$route.log"
done
diff <(grep -E '^RITUAL_(CLOCK|EVENTS) ' main.log) <(grep -E '^RITUAL_(CLOCK|EVENTS) ' live.log)
```

Each clock entry hashes combat time and each unit's ID, position, HP, attack cooldown, hit stop, support cooldown and target. CSV trace hashes use SHA-256 of the parsed array serialized with Python `json.dumps(array, separators=(',', ':'))` in UTF-8. The renderer and local presentation are checked separately using `RITUAL_VIEW`. For inspection, pass a writable frame directory after the plan and use a graphical 1280 × 720 GL Compatibility session without `--headless`.
