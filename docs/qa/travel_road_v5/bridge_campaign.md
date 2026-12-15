# Bridge campaign validation · 2026-12-15

**Travel 2.11 · 2026-12-15** — Bridge rescue text counts actual heroes. Leave and loot share the rescue approach to keep the second hero off captions. Careful crossing with Jack uses a lower one-line caption and a fade tied to his clearance. No changes to rewards, saves, card eligibility, battle code or duration.

[Native Godot 4.7.2 capture](https://github.com/zampolit73/Misdeal/actions/runs/49465107954) on e8310fa vs 094b9a3. [Artifact 16843393992](https://github.com/zampolit73/Misdeal/actions/runs/49465107954/artifacts/16843393992), SHA-256 b9a80deec65f83d420039be4448c8dc09a5b6b142535cc06940d0a059fd582d4. Keep the test workflow and capture script on the QA branch. Road smoke 12,284 checks / 109 contexts. Live routing 2,207 checks / 112 contexts. No failures.

## Reproduction

Isolated profiles, seed 17128, 24 fps fixed simulation, Dummy audio. The harness starts at the campaign table with a chosen protagonist. It emits button signals in real scenes. The first deal contains banner_seamstress and rattling_bridge. Continue returns through Travel to the table with bone_swarm and graveyard_ambush. Three cases select bone_swarm, use the visible plan start control and run 64 active combat frames. No victory or save reload coverage.

| Case | Starting state | Output | Minimum gap in 1280×720 coordinates |
|---|---|---|---:|
| Duo | Knight, ordinary opening | 960×540, recruit, scar, two heroes in combat | 43.76 |
| Trio | Knight plus preset Mage | 1280×720, recruit, scar, three heroes in combat | 16.18 |
| Jack | Ranger plus preset Mage, Knight and Jack outcome | 1280×720, careful, three heroes and Jack in combat | 12.04 |
| Leave | Knight plus preset Mage | 960×540, leave without Ranger, return to table | 16.18 |
| Loot | Knight plus preset Mage | 1280×720, +20 gold without Ranger, return to table | 16.18 |

Jack requires Ranger in the party. The Jack fixture exercises careful crossing, not a natural recruit-plus-Jack deal. Gap is caption top minus projected lower edge of visible sprite bounds overlapping its horizontal range at caption alpha ≥0.1. It includes transparent margins. The [first capture](https://github.com/zampolit73/Misdeal/actions/runs/49463860424) measured −27.96 for Jack and −104.96 for leave. Its old hidden battle button bypassed the plan and one shutdown reported resources still in use. Discard its combat evidence.

The final run unloads each scene before quitting. Godot still reports 10 ObjectDB instances at exit for table returns and 32 after combat. Cause unconfirmed. Next isolate table-only and battle-only teardown before attributing warnings to Travel. Release review and Q08 remain paused.
