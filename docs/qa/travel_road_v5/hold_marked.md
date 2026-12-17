# Travel 2.26 · Holding a sealed card

On f67e00a all 13 push checks passed. Holding the marked offer actually recorded a refusal, but the button did not disclose this. The Wizard promised a two-deal return even for the Candle Seller delayed by mandatory combat. Moving off the other card restored old dialogue or reward feedback instead of the confirmation.

The updated Table explains a refusal on the marked Hold button, keeps the confirmation for the current visit and distinguishes the second refusal when Defiance becomes available. A failed save retains priority. The hold tooltip and the extra rule for non-combat cards explain the possible delay. No change to RunState or the save contract.

## Routes and controls

The [QA branch](https://github.com/zampolit73/Misdeal/commit/e1ec00a32a5743f89ac90f8d1c9f07966d52448d) contains the menu driver, two diagnostic checkpoints taken before Hold and the keyboard probe. Godot 4.7.2 Linux, Knight, recruit policy, assault plan, fixed 60 fps headless. Hold the first sealed offer and select the other card. In a separate replay, write the Table slot immediately after the hold, reset and use the Continue service before selecting the other card. This exercises restoration in-process, not a full menu restart.

| Seed | Held | Deal | Back | Future neighbour without reload | Future neighbour after Continue |
| --- | --- | --- | --- | --- | --- |
| 32428 | Bone Swarm | II | IV | Borrowed Boots | Rattling Bridge |
| 32447 | Candle Seller | III | VI | Threadbare Theatre | Defiled Laboratory |
| 32462 | Bone Patrol | III | V | Gravedigger Shop | Bone Tax |

The twelve runs covered the original and updated Table in both modes. Within each mode the return hands matched across revisions. One seal refusal and one return were recorded per run. The old seal did not return. Reloading changed the future neighbour in these samples on both builds. This alone does not demonstrate lost state or a requirement to precompute future offers.

The controlled GUT test covers zero or one prior refusal, duplicate activation, mouse preview, keyboard focus transfer, unchanged gold, no new danger and exactly one refusal after restoring and choosing the partner. The second refusal readies Defiance once. The focused four scripts passed 16 tests and 396 assertions. Early stops of the external campaign driver can emit audio object cleanup warnings. Windows was not tested.

[Native Linux capture](https://github.com/zampolit73/Misdeal/actions/runs/49957688907) passed eight processes. Use the left arrow on 32447 and the right arrow on 32462, then Up and Enter. The [16 frames and logs](https://github.com/zampolit73/Misdeal/actions/runs/49957688907/artifacts/17072369781) cover both builds at 1280×720 and 960×540, before activation and with the partner focused. All eight RGB differences were confined to the Wizard line. ZIP SHA-256 71d96fbcba831335de66fd131ec61f3ee8760a3fba0ff2d52a2b2473d7bf4e58.

Local Godot 4.7.2 GUT passed 586/586 tests across 101 scripts in two groups (575 + 11), with 114,444 assertions. The existing 26 GUT warnings concern numeric comparisons and unfreed children.
