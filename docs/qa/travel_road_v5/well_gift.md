# Whispering Well · Accept the gift · Travel 2.18

The previous gift overlay faded in a spare rectangular piece of masonry along with the bottle. The original painted rim now stays in place. Only gift_upgrade loads this insert. The vessel lies on the lip, a gloved hand reaches for it, the neck dips below the frame for the sip, and the traveler sets the flask back down. A single falling drop leaves a wet patch. The camera returns to the original party. No change to the 6.6 s clock, resolution, upgrades, sound cues, narrator or saves.

## Reproduce

- Road preview, scene 2, gift_upgrade. Inspect 2.39–4.26 s. The hand closes at 2.67, the existing handoff is 3.22, the drop falls from 3.61 to 3.78 and the flask rests at 3.88. Seek across the cut in either direction. Check finger contact and that no piece of the old slab or coin edge appears.
- Seed 17127 gives whispering_well and moon_seal. Select the Well, accept the gift, continue and verify one resolved card on the next Table. The QA driver sets 50 gold. The solo case starts with Mage at 1280×720. The 960×540 Ranger case recruits Mage and Knight and gives Jack to the party in the test setup. These are controlled tests, not natural full runs.

## Art sources

These original project files were checked against the blobs on e6b7069be3d6ade7230036e5af2ac37f596c0e0a. Only runtime geometry and existing lighting are used. No new imports. SHA-256 values follow.

- assets/pixel/travel/batch_03/scene_04_whispering_well/master/scene.webp — 07656206c6737645c63ce0517d2cd51729ce0830d34d45df0716b4c0104356e0
- assets/pixel/travel/batch_03/scene_04_whispering_well/outcomes/gift_upgrade.png — 53c401f640dd710647bd545edfe8b353d3fcf8814a7cf1e66b844b3b4df0f4b8
- assets/pixel/travel/pilot_01/lost_purse/animation/safe_grip.png — 9d06e882d92926dc66540a6321322934e815cc0ab553e97997f3a0494fafbe81

## Verification

[Initial inspection](https://github.com/zampolit73/Misdeal/actions/runs/49778582219) caught an edge of the purse coin at the index finger. [Revised QA commit](https://github.com/zampolit73/Misdeal/commit/2dae4a79b47830d2e7b2e82cc1d1ec286f659239) on qa/travel-218-flask trims the glove and refines the flask silhouette. Test drivers and workflow stay on the QA branch.

[Final run](https://github.com/zampolit73/Misdeal/actions/runs/49779837435) · [QA artifact](https://github.com/zampolit73/Misdeal/actions/runs/49779837435/artifacts/16989763471) · 14-day retention · sha256:0ce215650b7875e9d2ee492a34a3c032ce135ec622633d8e1b9c9fe434770209

- Godot 4.7.2 Linux GL Compatibility under Xvfb. Road smoke 13,465 checks over 109 contexts. Live transitions 2,245 checks over 112 contexts, including pause and single completion on skip.
- The actual F6 preview was sampled at 13 times including reverse seek and restart. MovieWriter ran at 24 fps for six Table → event → Travel → Table routes. Two original and two revised gift runs, plus paid relic and leave controls. Gift retained the one-upgrade gain, unchanged gold and −15 party HP bonus. Displayed HP also depends on the upgrade.
- A local Godot 4.8 geometry scan at 240 samples per second covered 15 party orders, with Jack whenever Ranger was present. No sleeve edge or party sprite entered the insert. Automated captures do not check Windows hardware performance or player input.

## Import observation

The first headless editor import finished loading the layout and then aborted with `corrupted size vs. prev_size while consolidating`. The existing import retry succeeded. No script, shader, resource or shutdown error appeared in any of the six campaign logs. A similar editor exit failure occurred on the [base revision](https://github.com/zampolit73/Misdeal/actions/runs/49774431253) before this change. The cause is unconfirmed. The runtime was checked on e6b7069 plus the gift changes. The later Death Wager flanking commit touched no travel or event code.
