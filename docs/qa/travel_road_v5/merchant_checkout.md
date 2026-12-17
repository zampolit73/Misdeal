# Travel 2.31 · Merchant checkout at VIII

On 6f5afe5 a rapid pair of Enter presses bought two different items. The first purchase disabled the Usurer Key and focused Dead Man's Shield. The second press immediately bought that shield. Gold fell from 200 to 150 to 110. Repeating the same sold action was already rejected.

The merchant now ignores repeat ui_accept presses for 300 ms only on a control that receives automatic focus after a successful purchase. Losing focus clears the guard. A failed purchase does not arm it. Mouse clicks, explicit navigation, prices and save data are unchanged. This also protects the return button when all remaining offers are unavailable.

## Verification

Godot 4.7.2 Linux headless. An isolated driver resolved eight offers through RunState with a controlled rest, balance and stock. It exercised real merchant controls and the pause and main menus. Battles and shop contents were controlled. No Windows session.

- Viewport Enter events reproduced the unwanted second purchase on the parent. After the patch the rapid pair left 150 gold and one item. A later Enter at 350 ms bought the shield for 40. Explicit focus movement allowed immediate training for 45. At 50 starting gold, the rapid pair left the shop open.
- With the temporary save path blocked, the key purchase preserved the original slot, 200 gold, 50-gold shield and empty archive. Retrying and emitting the same action twice created one sold item, one discovery and a 200-gold backup.
- Save & Exit and Main Continue retained five stock entries, the sold key, 150 gold and a 40-gold shield. Buying the shield left 110 and a 150-gold backup. A second Continue showed both sold. Leaving and reloading returned to Table after VIII with two relics, two discoveries and 110 gold.

Focused GUT passed 112/112 tests in ten scripts with 3,842 assertions. The build relic suite reported 26 unfreed child nodes. The isolated outcome save suite passed 12/12 without warnings.
