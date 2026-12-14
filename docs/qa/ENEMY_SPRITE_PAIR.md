# Southern Road · two-character review build

15 December 2026. Compare with main d8c5d1924cc01c3dfd54d849cec15cc6e48664f8. F6 on scenes/dev/qa_hub.tscn → II → БОЙ → «Подожжённое сено» or «Гарт, хозяин Южной дороги», trio, second wave. Check alternate footfalls, release to low grip, mantle silhouette and the pass from one step to the next. Only two runtime asset blobs change. Same frame counts, scale, contact times, collision, gameplay, sound and save data. No CI or capture scripts included. This is a review branch, pending visual approval.

## Поджигатель · road_firepot V3.3

- [Source master and original audit](https://github.com/zampolit73/Misdeal/tree/977947ad938bebd463c34e9dbe302147bb822d97/docs/qa/firepot_master), [walk and recovery packers](https://github.com/zampolit73/Misdeal/tree/2459c19a02fdf13023bc71a81d20d4bed7197c9b/docs/qa/firepot31), [prompt summaries, generation IDs, exact tested input](https://github.com/zampolit73/Misdeal/tree/1539d740dd60f87bdd3b171feae28a8e51e9a247/docs/qa/firepot_ab).
- Copied thrower.webp.b64 unchanged. Decoded WebP SHA256 c6dba09c659bd006e2517935247d6866c795e1dab0fcafdc0be58a52707dcd4a. Original release asset Git blob 1f6fe575b10e27cb85f230f0af86a95b4a24b438.
- The V3.3 jar at the belt is smaller than the idle jar. Inspect the return at normal speed in the [three-way capture](https://github.com/zampolit73/Misdeal/actions/runs/49407368499).

## Гарт · gart V2.1

- [Gart V2 and source chain](https://github.com/zampolit73/Misdeal/tree/602606444140925bcf0b9a958c76686ba58cc67c/docs/qa/gart_idle_v2), [V2.1 passing-pose source, prompt, packing and input](https://github.com/zampolit73/Misdeal/tree/c103b3e48ccca0902875dcb90d24b91df15e9de3/docs/qa/gart_ab).
- Copied gart_v21.webp.b64 unchanged. Decoded WebP SHA256 45c6782c7e84d824ecc7ffe1ada6bbb4fbb92c06c624034bbe995372e8a7364b. Original release asset Git blob c0abd36b8a174b6f531264f042c1579eddd9496f.
- V2.1 changes only walk cels 1 and 4 from V2 (zero-based). [Native comparison](https://github.com/zampolit73/Misdeal/actions/runs/49407371089) includes the default and deserters_left wave compositions.

Both images originated from project-only references via OpenAI ImageGen. No external artwork, models or authoring dependencies are included. Existing source archives preserved. Registry entries cover project lineage and exact files, not distribution clearance. See the [project license policy](../LICENSE_POLICY.md).
