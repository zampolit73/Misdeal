# Misdeal historical content review · Windows x64 · 29 December 2026

Baseline 0e1dd62ac0c52cf02d7daa3e6a467cd9a6272c14. [Inventory](https://github.com/zampolit73/Misdeal/actions/runs/52466833210) and [inspected export](https://github.com/zampolit73/Misdeal/actions/runs/52466833326) at 16736eac6dcd837b70bd299afba1fe9a9696a4c3. This is an internal engineering record for the game. It does not approve publication, separate reuse of reference materials, sale of source archives or distribution of development tools.

## Origin and scope

The project owner confirmed on 29 December that the initial card back, table background, wizard and five character WebPs were generated in ChatGPT from descriptions. In a separate response covering the stained glass, Travel 01–03, arenas, cards, UI, units and archived inputs the owner confirmed the remaining early graphics used descriptions or the project's own generations and no outside materials. This attestation concerns artwork. Documented external fonts, sound recordings and libraries retain their own terms. Original prompt transcripts are incomplete. The evidence is an owner declaration linked to file hashes, supplemented by project records.

[OpenAI Terms of Use](https://openai.com/policies/terms-of-use/), effective 1 January 2026, Content section, reviewed 29 December. The allocation of output rights between provider and user is subject to applicable law, user input permissions and third-party exceptions. Outputs can be similar. No exclusive rights or legal opinion inferred. Reopen for conflicting evidence or a different provider agreement.

## File accounting

THIRD_PARTY_ASSETS.json pins the full paths and SHA-256 values. Of 2,065 previously unassigned paths, 12 are project synthesis and 24 are shader programs [reviewed separately](december-rights.md). The other 2,029 paths have 1,943 distinct digests. 640 paths have a digest present in at least one of 18 historical provenance files. Matching bytes corroborate the source trail but do not grant rights. The following counts refer to the inspected export before stripping production notes. The final candidate manifest takes precedence for actual inclusion.

| Family | Direct | Import or remap | No path match | Hash in prior record |
|---|---:|---:|---:|---:|
| QA documents | 0 | 0 | 564 | 0 |
| Source archives | 0 | 0 | 144 | 11 |
| art | 0 | 8 | 0 | 0 |
| battle | 44 | 35 | 0 | 1 |
| card_unification_v1 | 60 | 0 | 0 | 0 |
| class_select | 2 | 3 | 0 | 0 |
| concepts | 0 | 0 | 2 | 0 |
| event | 25 | 1 | 0 | 0 |
| events | 37 | 0 | 42 | 0 |
| intro | 1 | 11 | 0 | 0 |
| main | 9 | 2 | 0 | 1 |
| reward | 0 | 1 | 0 | 0 |
| run_end | 1 | 5 | 0 | 0 |
| story | 1 | 26 | 0 | 1 |
| table | 9 | 8 | 0 | 0 |
| travel | 548 | 0 | 13 | 525 |
| ui | 74 | 203 | 0 | 98 |
| units | 131 | 19 | 0 | 3 |

- The 1,465 asset and archive entries include project crops, composited layers, split text chunks, encoded image data, SVG decoration, timelines, metadata, import markers and local production records. Their underlying art is covered by the declaration. The acquisition date records recovery into this review, not creation. The 564 documentation records are excluded from player content. The separate QA AVI, compressed balance log, lab model and SVG template are also outside the player package. QA, source archive and test evidence is retained privately.
- [Stained glass](../../assets/story/a1v2/CODEX_TASK.md) specifies the 1122×1402 master. SHA-256 b9bc84cde40956182ad22e049c56f1db034c95d8c6ab02b8ba9c12888a0e1f27 matches approved_vitrazh_memory.png. [Pilot](../TRAVEL_PILOT_BATCH01_V3.md), [Batch 02](../TRAVEL_BATCH02_V2.md) and [Batch 03](../TRAVEL_BATCH03_REVIEW.md) identify archived inputs, retained layers and transformations. [Visual registry](../VISUAL_ASSET_REGISTRY.md) tracks selected variants, repaints and QA-only work. Retaining a reference to support a texture loader does not promote a prototype to accepted game content.
- Repository scripts, game data and configuration are project source. Reviewed the tracked file categories and dependency inventory for packaged code, plugins, fonts, source archives, shader programs and recordings. No separate native extension or bundled executable dependency identified. Godot 4.7.2 notices, Liberation Serif OFL, shader math MIT text, MakeHuman asset documentation and audio credits are staged by the package audit. GUT and its fonts are development-only. Development and authoring tools remain outside distribution. [Credits](../../THIRD_PARTY_NOTICES.md) take precedence over the project-origin declaration for external inputs.

This assessment relies on the stated source history. No claim of a complete independent code authorship investigation. Future changes need their own review. Owner pause on publishing remains in force.
