# Demo Readiness 10.0 — player acceptance checklist

Baseline: game runtime `411a05c`, Godot 4.7.x / Windows target. Internal test only. These are pending human checks, not completed tests.

| ID | Scenario | Acceptance |
| --- | --- | --- |
| F5-01 | Main → New Game, select each protagonist | Clear selected hero, proper intro/table, no unintended overwrite of an existing run |
| F5-02 | Act I cards, event inspect/Escape, choice and Travel | Inspection is non-committing; one payment/reward; pause/skip does not duplicate the choice |
| F5-03 | Preparation, autonomous fight, result | Clear team/readouts, attack/impact timing and sound, Jack readable where recruited; no stalled combat |
| F5-04 | Legitimate XIII victory → Southern Road | Comic plays naturally, confirm landing once; party/absolute HP/gold/build and run UID preserved |
| F5-05 | Act II event and battle → Pause → Main → Continue | Exact next offers/active card/HP/gold/outcomes; no reroll or double grant; no repeat comic |
| F5-06 | Close and relaunch application on a safe checkpoint | Same committed checkpoint, not a fresh game or partially recorded animation |
| F5-07 | Defeat/Last Deal/paid retry/refusal | Correct offer once across acts, same price after reload, terminal refusal/second defeat |
| F5-08 | Gart XIII, ending, Main | Real result; terminal Continue unavailable; archive has same run and ending |
| F5-09 | Sound at normal speed (headphones/speakers) | Bow/impact and boss phase distinct; steps not incessant; music/ambience do not drown important cues; no unpleasant clipping |
| F5-10 | Windowed/fullscreen and supported target display | No clipped actions or inaccessible readers; record resolution and actual hardware; do not infer retail FPS from fixed-rate captures |

For every defect save revision, protagonist, seed/checkpoint if available, exact steps, expected vs actual, screenshot/clip, and whether progression was blocked. Keep a copy of a test save separate from the normal player profile. QA evidence must distinguish automated, native render, and human acceptance. Do not report completion from the checklist alone.

Current recommendation: conditional internal GO; public distribution NO GO (strict license gate / package review incomplete). See [release policy](../../LICENSE_POLICY.md), [campaign gate](../../../.github/workflows/f5-campaign-native.yml), [rights gate](../../../.github/workflows/release-rights-audit.yml).
