# Cards 6.2 — 2026-12-13

Production implementation d46e4f00 on 3ec0419a. Selective integration from [QA](https://github.com/zampolit73/Misdeal/tree/fe14e4fdb26fec2b694076bc7a6aaf4443f677b7). No artwork, atlas overrides, registry edits, export changes or QA workflow promoted. Illustration pause remains active.

Printed 185×338 offers with a 41 px gap, engraved paper, individual wear, shadow, turn, selection and discard are default. MISDEAL_CARDS51=0 selects legacy presentation for diagnostics. Use left/right to focus, I or right click for details, Esc to return. Act II locks input until both offers settle.

Godot 4.7.2 Linux headless, default layout with original art catalog. GUT 530/530, 109324 assertions, 26 warnings. Road 3463/3463 including keyboard round trip. D274, D289, D315, D316 passed after updating layout expectations. Resource check 54, Act I text 48, Road titles 46. Road battle fixture still logs custom_samplers diagnostics. Local QA checkout retained unused art files. [Prior native motion run](https://github.com/zampolit73/Misdeal/actions/runs/49088523058) used QA art. Next verify the integrated main visually in Windows F5, including both choices and reader return at 1280×720 and 960×540.

## 6.2.1 — Windows text fit, 2026-12-13
[Windows and Linux production review](https://github.com/zampolit73/Misdeal/actions/runs/49093173765) on 696e0796f550364e1f66a651e7382f81fc61ce12. QA workflow stays on qa/cards62-production. Same three source/test files promoted. Windows first exposed a third line on Gart's offer, then 27 descriptions overflowing across both acts. Added bounded horizontal fit and restored label metrics on reuse. Measured real label lines including interline spacing. No copy or art changes.

Godot 4.7.2 Linux GUT 530/530 (26 warnings). Hosted Windows GUT 37/37, Road 3463/3463, Act I 48 and Road 46 fit checks. Windows ANGLE and Linux GL scripted frames at 1280×720 and 960×540. Windows artifact 16667078191, rest and return pixel-identical at both sizes. Headless battle custom_samplers messages persist. This covers controlled scenes, not a local Windows F5 run. Next check Hold and Fate keyboard transitions with a live campaign. Illustration work remains paused.

## 6.3 — Hold and Fate focus, 2026-12-13
Reproduced lost focus after R then Escape on the right offer at 0c63bf77. Capture the focus owner before hiding the table. Explicitly link each Hold button to its own offer and move focus to the other card after successful Hold. No automatic selection or rules changes.
Linux Godot 4.7.2 headless, controlled real table scenes. Targeted GUT 12/12, 173 assertions including both sides, return to Hold, Enter and unchanged pair. Road 3465/3465 including R and Escape on the second offer. Existing battle custom_samplers diagnostics persist. No Windows or controller pass this revision. Next check gamepad and single offers.
