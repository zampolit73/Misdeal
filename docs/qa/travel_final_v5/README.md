**Superseded by [source-art revision](source_revision.md)** after player feedback. The generated plates below are retained only as the previous preview/rollback evidence. The current F6 uses original approved masters and outcome art.

# Final five Travel V5 candidates — 2026-11-28

**Preview only.** Five previously unstaged Act I locations; pull main, open
`scenes/dev/travel_final_v5_preview.tscn` and F6. Z/X location, left/right
committed outcome, 1/2/3 party size, Q/E composition, J Jack, P pause,
R/Space replay, H hide HUD, M audio. No change to production allowlist,
rules, card art, rewards, save data or V4 paths.

- Unsent Letters: a continuous village/posthouse composition, the existing
  20-cel bone pigeon and per-frame beak anchors; letter release, reading or pass.
- Banner Seamstress: human-scale worksite in the ruin arches, registered
  working gesture and cut-banner state; bandages, preserved standard or pass.
- False Weights: quartermaster and counter at the wall; visible sacks, spilled
  grain and opened door only on fair, coin payment on silence, untouched on pass.
- Last Signal: watchman beside parapet, registered hand and empty-pole state,
  torn oath or removed signal bowl, or pass.
- Faceless Card: one table, palm-sized cards; all 15 committed Batch03 states.
  Each revealed face and physical reward/payment matches its original outcome
  (mask, empty face, lines/scars, burn/ash, two absent witnesses, relic,
  upgrade or coins). The original artwork and narration are authoritative;
  no reward is generated or granted by the film.

Shared 6.6s continuous scene, HD party, adult Jack, physical scale, registered
props and outcomes, existing audio. The common continuous base gains a
presentation-only pass-through hook; its default is unchanged ('leave').
Final Five IDs additionally accept 'passed' without an artificial stop.

## QA

Godot 4.7.2 isolated F6 component smoke: 79 eligible contexts / 6,825
assertions / zero failures ([log](smoke.log)). Covers all 27 resolved IDs
(four scenes × three outcomes and 15 Faceless Card states), party and Jack
variants, 8 sampled times, exact face plus single reward/payment object
(no premature effect), original outcome clock, stance and grounding,
deterministic replay and F6 controls. Existing previous-session regressions
on the same common renderer: [Ritual live](ritual_live_regression.log),
[Relic live](relic_live_regression.log), [Ritual preview](ritual_preview_regression.log).
[Sampled compositions](samples.jpg) are offline composites of actual Godot
sprite transforms from before the last rare-card atlas correction, not a
native framebuffer; shader output/audio and native motion acceptance are
pending. Production remains 16/24 approved, all eight other locations staged;
do not opt in either unapproved batch without explicit player acceptance.

## Project-only provenance

Pinned reference revision: a38ba0ad112def29d4df501e2d0c60f76a5f8f42.
Existing source art: `last_dawn_posthouse`, `last_dressing_station`,
`dead_rations_granary`, `pilot_01/last_signal` and Batch03
`scene_08_faceless_card` (including all fifteen original outcome images).
Generated continuous wide compositions retain those locations, project
heraldry and identity, and clear architectural paths; five 1280×720 WebP
plates, five registered localized work/result patches, one 4×4 192px
prop atlas and two separate card/reward atlases. Card reward sprites are
recovered from the existing project's original outcome art. Existing 20-cel
bone pigeon, its beak anchors, HD actors and scene shaders/audio are reused.
No external asset or dependency introduced. The prior generation work
was recovered from the workspace, and the exact shipped file hashes are
recorded in THIRD_PARTY_ASSETS.json. Project-origin development inventory
does not establish commercial clearance; historical audit remains open.

Recovered generation source receipts (including intermediate options):
- `exec-aee749ce-bd52-4109-9baa-f09c528c9bc9.png`: `c02126a19fad45cc261233dee628289bc0e0913248cf8e4e49d064db45c08212`
- `exec-c517a7d1-ef7b-4a01-ba00-b85b10dfc1fb.png`: `0fd5cabba3f76baaeaa9459706b9a23869ba2dbd9227b0b50c2b7f740f1b3301`
- `exec-977c5815-bd51-4e13-b62b-ce7cd06e751d.png`: `304c005320cc03faf86963ff2a79de371a61c4d722c57ab1692c748ccadd5594`
- `exec-99cf0e61-1131-44d5-b385-7e985e4e4b11.png`: `9b7328fd625116775914dafc02911db5237b017088034609910eebe92f3924b6`
- `exec-39693cf4-9344-431e-9be6-ad4ad3142173.png`: `b23eb2e1cc5678721cd8ef3caa35822556d6f6c29fa75f2bd1735730afc8c503`
- `exec-bb2df311-d34c-4245-b547-d15d08a48340.png`: `97b068b1514eb27a88df116347addb30fe2795e0ed28591027b451a6af1d65d2`
- `exec-309a1533-a686-4e6b-97ff-9fc131554971.png`: `d03164d497fcbb64a99e0812347c38b5a97d991262fec10b2f6fe816f69ad889`
- `exec-d99ae220-00b2-4497-9c7e-ba7b246224ad.png`: `9ceb84dc45e2fd26467acdd0164064ecf7a96f774d54bf77e694034b8bf694b1`
- `exec-c4980362-dfdb-433a-937c-050b152ce909.png`: `631fed3585a8b764e8e7cf0a6ea6a84ba909224469f00ab43b6d0dee3767a0ea`
- `exec-db738309-9293-45c9-8c32-339dbe905cbd.png`: `011fb31b7f7ef61bc790cc846c754b9c4e4113bfc70657b8c4c6e93db98c8fc4`
- `exec-0fb8058f-b6c8-4bbe-bd7f-c784d9a190d0.png`: `04e648e69bbf8d6e606963aa0d53366df25b831d46aff46474dcd20797277108`
- `exec-23f89521-1e85-4556-a231-f066317a6e9a.png`: `2659e4a8328268bdcdd15932977709b0f417fe1307e3887497c8232dd7abcacc`
- `exec-29b93d1a-7814-42a3-b021-12e067f30869.png`: `8811f6da1ea7eb0524b6548df009ad2ef64927385516601a0a35c6bd762e9769`
- `exec-032873b2-9d04-43f2-8b22-242264bcefe9.png`: `229b0d76750e60033898bb76d21513bbfe523d9004464a77a2cce4b61d620b7e`
- `exec-4a9b2a8d-404a-4c15-a495-7bacf9c56ca5.png`: `97a7bf8242675c15f6037e1327618fa3feb53400976a831ce8422db501564ca9`
