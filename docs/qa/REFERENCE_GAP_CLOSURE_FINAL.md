# Reference Gap Closure 7.0 — wind-down and player acceptance

2026-12-10. Production runtime c60a014. This report closes the **new-candidate queue**, not the 21-criterion audit. Last damage caption candidate still completed success; combined main regression not yet green. No packaging or publication.

## Scope and evidence

412 reference records: 207 visually verified (180 static, 27 distinct-frame), 205 H without independent visual confirmation. Available-evidence research complete. Do not re-research inaccessible material without a concrete design need and a new access channel. Existing scoped technical evidence includes 492/492 GUT at prior revision 31cad2c, not a current full regression. See [crosswalk](REFERENCE_GAP_CLOSURE_7_0.md) and [handoff](REFERENCE_GAP_CLOSURE_HANDOFF.md) for exact run/artifact references.

## Fourteen local production improvements

| Item | Outcome |
|---|---|
| Armory | Prep HP/caption ownership |
| Mill | Live caption stability and ownership |
| Jack | Conditional occlusion contour |
| Homunculus | Differentiated warning and spill visuals |
| Fate history | More readable event text |
| Fate cloth | Background repair; residual seams |
| Trapper | Real trap progress and snare cue |
| Banner | Actual recipient support links |
| Travel | Local fades and contact cue requests |
| Scout | Intercept timer on actual objective actor |
| Medic | Healing cue follows actual recipient |
| Relics | Dossier names and full tooltip text |
| Burning Hay | Local flame/smoke motion |
| Mill Channel | Local cascade/reflection motion |

## All 21 criteria — remaining acceptance

| QC | Status | Next acceptance, not automatic new implementation |
|---|---|---|
| 01 Scale/perspective | Partial | Actual feet and readability at 1x in both acts |
| 02 Environment/Travel | Partial | Natural motion and event props during play |
| 03 Physical cards | Partial | Human review of material and residual seams |
| 04 Card inspection | Partial | Long and disabled content, return focus |
| 05 Typography | Partial | Supported Windows viewport and contrast |
| 06 Input/modals | Partial | Keyboard/pointer, cancel, no click-through |
| 07 Planning | Partial | Dense formation editing and target recognition |
| 08 HUD identity | Open defect/partial | Damage caption candidate b565fef; residual live leaders and density |
| 09 Reward/shop | Partial | Real purchase, reward, Continue and duplicate input |
| 10 UI motion/result | Partial | Natural-speed transitions, input recovery and skip |
| 11 Save/Fate | Partial | Three protagonists/endings and process restart, intermediate writes |
| 12 Event consequences | Partial | Representative real choices and downstream consequences; full 24/63 inventory not globally accepted |
| 13 Hero identity | Partial | Mage hood identity variation owner review; retain approved skill art |
| 14 Enemy readability | Partial | Natural role identification in different formations |
| 15 Relics | Partial | Actual mouse tooltip and additional detail states |
| 16 Locomotion/contact | Partial | Stop/turn/recovery, subjective contact at 1x |
| 17 Arena motion | Partial | Natural-speed motion, hardware performance, remaining profiles |
| 18 VFX truth | Partial | Cancel/intercept/terminal cleanup across other encounters |
| 19 Audio/readability | Partial | Listen on target device; no new audio without rights |
| 20 Menu/Continue | Partial | Pause/Main/relaunch, corrupt-save recovery |
| 21 Release/rights | Deferred | Owner paused Q08, ten strict blockers remain |

## Next action

1. Check existing [damage caption gate](https://github.com/zampolit73/Misdeal/actions/runs/48562504150) and [integrated regression](https://github.com/zampolit73/Misdeal/actions/runs/48563616477). Accept only proven candidate runtime + focused tests, with exact preimage/lease; no extra branches or broad reruns merely for cosmetic polish. If the candidate fails, record the actual blocker, retain baseline or make one narrow correction. 
2. User pulls main, launches ordinary F5 on Windows, plays one continuous run through both acts with real choices, at normal speed, then returns to menu and resumes. This is player acceptance, not a forced F6 fixture. No requirement to cover every permutation in one run.
3. Prioritize findings: P0 crash/data loss/softlock; P1 misleading rules, unusable UI or unreadable battle; P2 conspicuous visual/audio defects; P3 minor polish. Open only concrete reproducible P0/P1 or owner-selected P2. Do not restart research or repeat already verified isolated tests.
4. Preserve approved design. Observe physical card interaction, combat readability, travel, rewards, save/relaunch, both new arenas, audio. Record scene/card, symptom, steps and screenshot/video if available; never equate CI assertions with player approval.
5. No commercial release, export or distribution until explicitly resumed.

## Limitations

Paired native captures demonstrate local behavior and mechanical equivalence in the selected fixtures, not a full natural campaign on the owner's machine, subjective audio or visual quality, all possible outcomes, or target-device FPS. Fourteen live improvements, one final pending candidate, no claim that all 21 criteria have passed.
