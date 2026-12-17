# Travel 2.33 · Final camp and XIII

At 5d80bee the party header rounded fractional HP upward. A hero half a point short could appear to have the required health. The rite gave a price without naming the payer and the confirmation could show only the HP change. Both camps now display HP using the shared stat formatter, show the payer and price, and preview remaining HP when eligible. The blocked card states the required minimum. A successful rite reports the relic and the payer's actual change. The 20% price rounded up and one-HP minimum are unchanged.

## Verification

Godot 4.7.2 Linux headless, three processes on one disposable profile. Resolve twelve offers with controlled outcomes, handle intervening Wizard choices, rest at IV and leave the merchant at VIII. Use an existing Knight build, Ranger and Mage. Supply 30 Knight HP at XII. Exercise the real camp button, pause menu, Continue, milestone close and Table. The driver supplied headless render signals. Battles and Windows rendering were outside this pass.

- Save & Exit at camp and resume. Both visits show Blind Quiver, Knight paying 29 HP and 30 → 1 HP.
- Block the temporary save path. The failed payment leaves the live state, prior slot and empty archive intact. Unblock and press twice. One relic is recorded, Knight has 1 HP, Ranger 108 and Mage 96. The previous slot is the unpaid camp immediately after commit.
- Close the XII milestone and check the sole visible offer. Save & Exit and Continue again. One bone_warden offer, twelve resolved cards, no new camp, one relic and one archive discovery.
- Permanent tests cover fractional HP below the minimum, the exact boundary, duplicate input, rollback and a shield that increases max HP. The latter charges the displayed pre-grant price.

The focused run passed 121/121 tests in 11 scripts with 4,088 assertions. A separate rerun of both affected suites including the additional max-HP shield case passed 28/28 with 530 assertions. The runs overlap.
