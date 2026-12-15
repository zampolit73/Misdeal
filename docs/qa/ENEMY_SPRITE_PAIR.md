# Southern Road · approved combat sprites

Both characters were approved on 15 December 2026 following the [native comparison](ENEMY_ART_MOTION_NEXT.md). The two runtime files match [0547f5bb](https://github.com/zampolit73/Misdeal/commit/0547f5bb21cfe6864e21523733038bd17b5daa4f) byte for byte. Each 576×480 WebP contains 25 distinct 96×96 poses (4/6/6/3/6) and five empty cells. The change preserves scale, timing, combat logic, audio and save data.

**F6.** Open `scenes/dev/qa_hub.tscn` → II → БОЙ. Use the trio in the second wave of «Подожжённое сено» and «Гарт, хозяин Южной дороги». Check alternating steps and the low return after the throw, then inspect Gart’s stance and movement.

## Verification

[Production commit 82ab35e1](https://github.com/zampolit73/Misdeal/commit/82ab35e1c70d5220ef0c44a8e6b52e26d21ecd15) includes the approved pair on 416c3a8d.

The [13-run comparison](sprite_review/act2_pair_20261215.json) used d8c5d192. [Separate native replay on Travel 2.10](https://github.com/zampolit73/Misdeal/actions/runs/49465962944) uses the approved pair at 1280×720. Both native captures passed the game's AV checks. The extra raw-log comparison failed on Firepot because a runtime instance ID changed between processes.

[Two replay comparisons passed](https://github.com/zampolit73/Misdeal/actions/runs/49466901066) using the same captures. The comparison requires a one-to-one mapping of actor IDs and checks every other field, ordered events, attack poses, end result, atlas hash and original PCM. The QA workflow remains on its separate branch.

| Encounter | Reviewed artifact | Replay artifact | Observation |
| --- | --- | --- | --- |
| Burning Hay | 16817385562 | 16843889037 | 5278 rows. The sole difference was the Firepot ID in 647 rows. All 800 decoded frames before the victory overlay match. The 122 frames during the overlay differ. Outcome and sound match. |
| Gart | 16817575620 | 16844208500 | 9321 rows. Raw log, five attack frames, result and mixer match exactly. |

On Travel 2.11 (416c3a8d) with the approved pair, Godot 4.7.2 headless at 60 fixed fps passed Act II roles batch 2 (320/320), Gart only (459/459) and Southern Road deck (3465/3465). The deck smoke test does not pin global randomness. In an isolated test copy, setting seed(713) at the start of `_run` produced byte-identical logs with the original and approved assets, including the final Mage HP (34/96). Both headless variants logged the same Godot `custom_samplers` diagnostic for the hay backdrop. Development inventory covered 897/897 paths. Both release preflights still report ten pre-existing findings. No campaign or release certification.

**Reproduction.** The original V1 tools `pack_act2_living_roles.py road_firepot` and `pack_gart_atlas.py` use the earlier source rows. Use the pinned packers below for the current art. To recover the exact approved files, take only the two atlas paths from 0547f5bb.

## Поджигатель · road_firepot V3.3

- [Source master and original audit](https://github.com/zampolit73/Misdeal/tree/977947ad938bebd463c34e9dbe302147bb822d97/docs/qa/firepot_master), [walk and recovery packers](https://github.com/zampolit73/Misdeal/tree/2459c19a02fdf13023bc71a81d20d4bed7197c9b/docs/qa/firepot31), [prompt summaries, generation IDs, exact tested input](https://github.com/zampolit73/Misdeal/tree/1539d740dd60f87bdd3b171feae28a8e51e9a247/docs/qa/firepot_ab).
- Copied thrower.webp.b64 unchanged. Decoded WebP SHA256 c6dba09c659bd006e2517935247d6866c795e1dab0fcafdc0be58a52707dcd4a. Original release asset Git blob 1f6fe575b10e27cb85f230f0af86a95b4a24b438.
- The V3.3 jar at the belt is smaller than the idle jar. Inspect the return at normal speed in the [three-way capture](https://github.com/zampolit73/Misdeal/actions/runs/49407368499).

## Гарт · gart V2.1

- [Gart V2 and source chain](https://github.com/zampolit73/Misdeal/tree/602606444140925bcf0b9a958c76686ba58cc67c/docs/qa/gart_idle_v2), [V2.1 passing-pose source, prompt, packing and input](https://github.com/zampolit73/Misdeal/tree/c103b3e48ccca0902875dcb90d24b91df15e9de3/docs/qa/gart_ab).
- Copied gart_v21.webp.b64 unchanged. Decoded WebP SHA256 45c6782c7e84d824ecc7ffe1ada6bbb4fbb92c06c624034bbe995372e8a7364b. Original release asset Git blob c0abd36b8a174b6f531264f042c1579eddd9496f.
- V2.1 changes only walk cels 1 and 4 from V2 (zero-based). [Native comparison](https://github.com/zampolit73/Misdeal/actions/runs/49407371089) includes the default and deserters_left wave compositions.

Both images originated from project-only references via OpenAI ImageGen. No external artwork, models or authoring dependencies are included. Existing source archives preserved. Registry entries cover project lineage and exact files, not distribution clearance. See the [project license policy](../LICENSE_POLICY.md).
