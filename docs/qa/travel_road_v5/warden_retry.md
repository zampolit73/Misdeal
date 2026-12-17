# Travel 2.34 · Bone Warden and Last Deal

At 64dcceb, retrying the result save focused the first enabled action. On defeat that could charge the Last Deal on the next Enter. Failed payment also left unsafe focus. Both new regression tests failed before the fix (three assertions). The retry now returns focus to order review when available and clears focus from both choices in classic mode. A failed payment uses the same rule. Victory navigation, deal prices and combat rules are unchanged.

## Reproduction and verification

Godot 4.7.2 Linux headless. GUT passed 75/75 tests in ten suites (6,889 assertions), including test_battle_result_visual_v2.gd. The Act II production save smoke passed 373/373 checks.

Separate processes shared disposable profiles through Main Menu Continue. Resolve twelve fixture cards, rest at IV, leave at VIII, take the rite at XII with cost plus one HP. Use a Knight with Cleaver and Executioner alone for defeat, add Ranger, Mage and 45 party damage for victory. The Warden fought via the actual autobattler at fixed 60 FPS. Block writes by creating a directory at the slot's temporary path, then remove it before retry.

- Block choosing XIII. The Warden remains the only offer. Enter battle, close and continue to the same prechoice. Retry failed battle result saves with the same run ID.
- On defeat, retry and press Enter again. Order review receives focus. The offer stays pending and Scar Seal remains available. Fork this profile for both choices.
- Block payment and check that the slot and relic survive. Pay once and resume the rematch. The second loss ends the run without a second deal. Refusal with a save retry also ends the run. Each branch restores one history entry and disables Continue.
- On victory resume loot, double press and retry a failed claim. Gold changes from 20 to 45, with 13 resolved cards and one history entry. Block the comic transition and verify the original v3 slot. Retry into v4 and resume the offer with the same run ID, Blind Quiver, 45 gold and party HP of 64.8, 70 and 43.2.

The process driver supplied headless frame signals. Some forced scene exits reported live resources at shutdown. Normal desktop shutdown, Windows rendering and encounter balance remain unverified.
