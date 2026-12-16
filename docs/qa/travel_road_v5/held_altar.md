# Travel 2.23 · The Wizard returns a held card during a swap

## Observed path

Godot 4.7.2, Linux, fixed 60 fps, headless. The existing Act I control driver started a Knight campaign through the menu. The [observer](https://github.com/zampolit73/Misdeal/blob/f816d7f571ab434b84316d31f4e6ac347359866a/scripts/dev/held_route.gd) used real offer buttons, fights, rewards, camp and the hold button. It did not assign deck contents, hero stats, slots or battle outcomes. This is a targeted run with chosen inputs, not a frequency estimate or a manual playtest.

| Deal | Observed on the captured 32312 path |
| --- | --- |
| I | Rescue the Mage at the Well with blood |
| VII | The Wizard replaces Echo Crypt with Black Altar. Hold the Altar and enter Threadbare Theatre |
| VIII | Choose Unsent Letters |
| IX | The mandatory battle delays the held event. Select Crypt Guard |
| X | The Altar returns. The Wizard replaces Ossuary Gate with Firing Square. Leave the Altar alone |
| XI | The party has the same Mage and scar. No second recruitment or delayed hold line |

A second route (31865) returned the Altar on IX without the extra delay. Controls 30101 (Knight baseline) and 32272 (Knight recruit) had no swap at the moment of return. They kept the usual return line. The seed alone is not a replay file. On repeats the path could diverge at VII.

## Regression

Before the patch, the Table announced only the swap. The pending held_card_return was still present in the settled autosave. Continue on X or progress to XI and the Wizard would describe returning a card after the moment had passed. The Table now consumes the pending return only when its detail matches the card opposite the successful swap. All unrelated memories follow their existing path. No new saved fields or RNG calls.

The permanent Table test uses a controlled X fixture to verify both cards, the combined line, hover restoration, disk persistence, the one-shot count and Continue. The focused Table, hold and outcome suites passed 10 tests with 183 assertions. The isolated runner reported four instances and two resources on shutdown.

## Matched replay

[QA branch](https://github.com/zampolit73/Misdeal/commit/f816d7f571ab434b84316d31f4e6ac347359866a) contains the observer and a separate diagnostic copy of the natural pre-swap state. The diagnostic write is only for reproducibility. Normal autosave waits for the Table to settle. The snapshot is not part of the shipped game. SHA-256 5f49d5b39007810c0ed7dc0dc6547defffac718e969ca374ccccc31f9a35527e.

The [capture driver](https://github.com/zampolit73/Misdeal/blob/f816d7f571ab434b84316d31f4e6ac347359866a/scripts/dev/held_probe.gd) loads that checkpoint with the original cdb7184 Table and its revised counterpart. Each version writes its own settled autosave. A second process restores it through the Continue service. All four headless runs retained Black Altar and Firing Square. Only the old save replayed the stale return.

## Captured evidence

[Godot 4.7.2 native A/B](https://github.com/zampolit73/Misdeal/actions/runs/49850983086) passed eight processes, covering both revisions at 1280×720 and 960×540, on the return and after a separate-process reload. The new Wizard line fits in one line at both widths. The 960×540 frame also shows an independent mid-word wrap in the Firing Square title. It occurs in both revisions. Card layout was outside this dialogue fix. Windows and manual play were not verified.

[Frames and logs](https://github.com/zampolit73/Misdeal/actions/runs/49850983086/artifacts/17025755946) have limited retention. ZIP SHA-256 f31fa2d133a98c15c9b27730ebe328e35aa4994bdd044466d711cc12f4d587ae. Matching revised Table blob 0b02ebe4e83f094affa9df51b33b5beda9dd12d3. The full local 4.7.2 suite passed 575/575 tests and 114,214 assertions. It emitted 25 numeric comparison warnings and one unfreed-children warning.
