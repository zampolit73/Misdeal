# Travel 2.48 · Chronicle and grain division

The Chronicle previously showed an Act I victory even after an Act II loss. It now sorts and presents each campaign by its latest road snapshot, using completed ordinary cards + 1 for the reached card. It distinguishes a pending grain decision from a completed victory. Legacy rows retain the original display. No change to save format, achievement history, combat or dealing.

## Reproduction

Use an isolated profile. Start from the previous QA Act I victory with Knight, Ranger, Mage and +45 party damage. Set the gateway route seed to 34 before entering the road. Use offered cards and real battles.

1. Choose southern_ruts (wheel), two_uniforms, bread_with_crown (take_ration), borrowed_bed (rest), no_banners_fire (escort), pine_marks and grain_ledger (check for 14 gold).
2. Exit the process after VII. Resume from Main. Choose marked_contractor (pass), last_lodging (rest), sealed_granary (Ranger priority index 3), two_wagon_seats (carters) and carters_in_ditch (fix).
3. Defeat Gart, focus division and press Enter. The ledger and repaired wagon unlocked division through ordinary choices. The slot and matching archive entry both recorded divide with 35 gold remaining in the slot. No Act II flags or combat results injected. This does not assess default party balance.

## Verification

Godot 4.7.2 Linux headless at fixed 60 FPS. Campaign save 401/401 and Southern Road 3505/3505. The campaign suite covers legacy selection, ordering, pending choice, defeat, three destinations and incomplete nested data. Measured longest tested list outcome 132/174 px, detail heading 245/408 px and road summary 272/422 px. Windows visual review pending.

On isolated copies of the city and villages saves from 2.47 and the new division save, load Main, check disabled Continue, visit Archive → Chronicle, return and start a new run preserving memory. All three reached Intro with zero cards, empty relics and event outcomes, no active slot, an identical .previous backup and one preserved campaign record with the correct destination.

Next verify an actual early road defeat across restart and both new-game options, including memory retention versus reset and preservation of earlier archive records.
