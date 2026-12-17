# Travel 2.41 · Healer and wave orders

On offer VII after the toll book, a healthy party could press Enter and spend 10 gold for zero healing (28 to 18). River Healer now rejects that action in the resolver, explains the disabled choice and focuses free departure in the campaign and F6. Funding stays an explicit purchase. Disabled purchases show price only. A wound of 0.5 HP still qualifies. Prices and the 22 HP per hero cap are unchanged.

Three Stone Knocks previews the second wave. Intermission shows the Support priority in both deployment and plan views. This is advice only. Target selection and combat rules are unchanged.

## Reproduction and checks

Godot 4.7.2 Linux headless, fixed 60 FPS, isolated boosted profiles. Restore from Main via Continue after VI with toll_book, 144/108/96 HP and 28 or 46 gold.

- Select the healer and restart. Try treatment directly. Block the temporary save path, choose fund or leave and verify rollback. Unblock, retry and repeat input. Only funding sets infirmary_supplied (28 to 18). Departure retains 46 gold.
- Select the battle. Interrupt at intermission after editing the Ranger order. Continue restores the card before combat. Set the first Ranger order to Support between waves and start. The field medic was the first target on both profiles. Blocked save retained the prior slot. Retry credited 14 gold once (42 or 60 total).
- Continue after either card restores offer VIII with the book. Check act2_no_banners_fire and act2_watchtower_whistle next.

Six regression suites passed. Southern Road 3465, campaign save 391, enemy roles 197, event choices 2071, river deck 776, Red Sails 74. Separate forced-exit probes sometimes logged resources still in use at teardown. Windows rendering was not examined.
