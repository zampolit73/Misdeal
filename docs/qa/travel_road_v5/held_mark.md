# Travel 2.25 · A mark on the return deal

The [2.24 handoff](held_wager.md) called for checking the seal on either side. On b034cfc the return line did not identify the card. Focusing the marked offer left the return line in place and hovering showed ordinary flavour text. Only full inspection described the trade.

The Table now reads the pending card ID before consuming the existing memory. If both the promise and the mark are in the hand, the Wizard names the card and says where he put the seal. Full inspection and both preview inputs use the same live reward and enemy damage bonus. The save error retains priority. No RunState or save-format changes.

## Observed routes

Godot 4.7.2, Linux headless, fixed 60 fps. The [control driver](https://github.com/zampolit73/Misdeal/blob/25a9bf61c1ae2091ed917e0ae57db82245eff8ab/scripts/dev/mark_route.gd) starts from the menu as Knight with recruit policy and assault plan. Hold the left card on I and take its neighbour. No injected cards or battle outcomes.

| Seed | Held | Taken on I | Mandatory II | Mark on III |
| --- | --- | --- | --- | --- |
| 32447 | Whispering Well | Rattling Bridge | Bone Shepherd | Whispering Well, left |
| 32462 | Ash Rest | Banner Seamstress | Graveyard Ambush | Bone Swarm, right |
| 32468 | Lost Purse | Borrowed Boots | Grave Crossfire | Lost Purse, left |

The settled state dictionary matched the original in all three runs. Save timestamps and run IDs are outside this comparison. Reopening the diagnostic slots through Continue, then emitting the chosen button signal twice, covered six decisions. The three marked choices paid 20 gold once and activated danger. The other three did neither. This check ends at commitment, before scene navigation. It does not measure actual damage in combat.

The permanent test controls the side of the mark. It checks both hands, one return memory, preview, focus, mouse exit, state stability and restoration from disk. A separate copy test exercised all 47 non-boss names on both sides. All 94 lines fit. The III, VII and IX preview probes showed 20, 30 and 40 gold with the same 15% danger. These are controlled layout checks, not 94 campaign runs.

## Verification

[QA branch](https://github.com/zampolit73/Misdeal/commit/25a9bf61c1ae2091ed917e0ae57db82245eff8ab) contains two settled diagnostic saves and a keyboard probe. The capture starts after Continue and therefore does not repeat the initial promise. Diagnostic saves and observers stay off main. The focused suite passed 15 tests with 352 assertions.

The [Godot 4.7.2 native replay](https://github.com/zampolit73/Misdeal/actions/runs/49953765361) passed all eight processes. On III after Continue the keyboard preview previously kept unrelated castle dialogue. With the change, left and right focus show +20 gold and +15% enemy damage. Full inspection agrees and closing restores the focused card. At 1280×720 and 960×540 the only RGB differences are within the Wizard line. [Frames and logs](https://github.com/zampolit73/Misdeal/actions/runs/49953765361/artifacts/17071281376) have limited retention. ZIP SHA-256 4fff23de45f161a683d69b01d393e5af158c5f2325161661a53118fbe37393db.

Local GUT passed 585 tests with 114,400 assertions across 101 scripts in two groups (574 + 11). The 26 GUT warnings cover numeric comparisons and unfreed children. The separate choice probe terminated before navigation. One of six isolated processes reported two objects still alive at exit. Verbose early-exit diagnostics identified WAV audio objects. This does not establish a leak in normal scene transitions. Windows was not tested.
