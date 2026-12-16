# Travel 2.24 · Wager on the return deal

## What the player sees

Knight, seed 32428, recruit policy, assault plan, fixed 60 fps. From the menu, hold Whispering Well on I, choose Banner Seamstress and fight Bone Swarm on II. The mandatory battle delayed the return until III. The Well returned beside Graveyard Ambush at the same moment as the wager.

On 8370326 the generic wager took focus. Answering it replaced the pending return line before it could appear. The updated offer reads “«ШЕПЧУЩИЙ КОЛОДЕЦ» снова на столе. Сыграем на удвоение?” The title comes from the actual pending return only when that card is in the current hand. A normal wager keeps the original copy. The UI neither consumes nor records memory.

The [control driver extension](https://github.com/zampolit73/Misdeal/blob/a758c6431445f1d916016a0b8dc80d828cfa7133/scripts/dev/wagerroute.gd) used the same route for acceptance and refusal before and after the patch. It writes a diagnostic snapshot while the modal is open. The checkpoint is for reproduction and does not change the normal autosave boundary. The seed alone does not guarantee an identical run.

| Action | Settled state and fresh process |
| --- | --- |
| Accept twice | One acceptance, debt and Sacrifice active, ordinary reward ×2 |
| Decline twice | One refusal, no debt or Sacrifice, ordinary reward ×1 |

Both branches retained the same two cards, one return in history and the decision as the next memory. Each replay opened the save through the Continue service in a separate process. The initial focused button was Refuse. A separate controlled unit case covered the second refusal and Defiance. Double activation emits the same button signal twice. It does not simulate two physical mouse clicks.

## Printed headings

The review of [2.23](held_altar.md) exposed the broken first word in Firing Square. The two-line fitting check allowed smart wrapping to move letters across lines. The printed title now checks individual words before accepting a font size. The existing minimum and compact fallback still apply.

| Act I card | Previous font size | Current font size |
| --- | ---: | ---: |
| firing_square | 22 | 19 |
| funeral_procession | 20 | 18 |
| chained_prisoner | 22 | 21 |

A Godot 4.7.2 headless pass measured 48 Act I Table entries and 46 Act II deck entries, including the boss. The vertical positions of adjacent characters within words identified three split titles before and zero after. All 94 titles fit within two visible lines. The other 91 retained the same point sizes. A separate width probe inserted every Act I title into the wager quote. All 48 fit at 17, with a maximum width of 559 in the 664-wide label. This measures typography only and does not claim that every card can be held.

## Reproduction

The [capture branch](https://github.com/zampolit73/Misdeal/commit/a758c6431445f1d916016a0b8dc80d828cfa7133) holds the two checkpoints, the probe and the workflow. Use the same snapshots on both revisions. Only the three runtime scripts change between the two runs.

| Diagnostic checkpoint | SHA-256 |
| --- | --- |
| wager.json · III | 1279e8b8662ea50f1e37b6a6a2f6bc513d79668a8e885fc8b613f0be38fc5f94 |
| altar.json · X | 5f49d5b39007810c0ed7dc0dc6547defffac718e969ca374ccccc31f9a35527e |

The Altar replay uses the natural swap from 32312. The pair frame then renders Funeral Procession and Chained Prisoner in the two existing slots for a controlled visual check. The underlying Altar dialogue stays in place. The pair is not an observed deal. The wager and Altar checkpoints and QA scripts are excluded from main.

## Verification

The [native Linux replay](https://github.com/zampolit73/Misdeal/actions/runs/49864469158) passed all 20 processes after clean import on Godot 4.7.2. The [28 frames and logs](https://github.com/zampolit73/Misdeal/actions/runs/49864469158/artifacts/17031212641) have limited retention. ZIP SHA-256 9789de173c39c766d8de6999565c9026e6f4649269d1fc8c6705c4f0dae16e9e.

At 1280×720 and 960×540, the only RGB differences in the three comparisons were within the affected title and quote regions. The four settled and reloaded views per resolution were pixel-identical between revisions. The focused GUT run passed 31 tests and 1,008 assertions. Two local full-suite attempts stopped during the independent art tests without a GUT summary. Check the main Godot PR smoke run for the full suite. Windows was not exercised in this capture.
