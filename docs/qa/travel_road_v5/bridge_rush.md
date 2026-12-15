# Travel 2.15 · Rattling Bridge · 2026-12-16

A successful rush accelerates through the loose boards and never switches to the side idle. On failure the leader brakes at 3.06 seconds, slips on the existing board, and resumes at 3.95 seconds. Each trailing rank brakes 0.12 seconds later and resumes 0.10 seconds later. Jack holds his own mark when the Ranger in front slips. Crossing captions account for the last rank and Jack. F5 and the road preview use the existing wood-step sample throughout the bridge. No art, outcome, reward, clock, save or encounter changes.

[Native run](https://github.com/zampolit73/Misdeal/actions/runs/49637448220) · [artifact](https://github.com/zampolit73/Misdeal/actions/runs/49637448220/artifacts/16925564082) · SHA-256 f1090db8d9a2dcf0f5a77a7c01c0c1ae53e11e68e646b335ae6cd6c1cab13614.
QA branch qa/travel-215-footing at 4fc97937dcae0c81e54c979e2aaede692d45eed9, control 2b9fcd1779343756e38a5c15b80f1d415d5151a5. The workflow and movie driver stay on the QA branch. Godot 4.7.2 on Linux, Xvfb, software GL, movie writer at 24 fps. The driver reported unsupported VSync. Recorded audio is from the engine mix. Physical Windows playback remains unverified.

Deal seed 17128, Ranger with Mage, Knight and Jack. Trigger the real event button with seed 0 for success or 2 for failure immediately before the roll. Both branches retain the same 3.22 second outcome timing. Each recording includes 162 frames with transition overhead. Minimum clearance is caption top minus projected sprite bounds at caption alpha ≥0.1 in 1280×720 units.

| Case | Control clearance | Revised clearance | Result |
| --- | ---: | ---: | --- |
| Rush, 1280×720 | −33.95 | 6.69 | +25 gold, 64 live combat frames with all four actors |
| Slip, 1280×720 | −36.79 | 5.78 | −20 party health, return to table |
| Careful, 960×540 | — | 12.04 | Return to table |

Every revised case showed a single uninterrupted caption reveal. Road smoke passed 12,480 checks in 109 contexts and live routing passed 2,245 in 112. Local 60 Hz position sampling covered five party arrangements per crossing. The first candidate moved Jack with the slipping leader and briefly hid the caption. The final regression test checks his planted position across the slip. A forced fast headless preview exit reported retained audio objects. The real-time preview and five campaign captures exited without that warning.
