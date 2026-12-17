# Travel 2.45 · Gart's last offer and convoy

The convoy card asked for a carrier, but the targeted shield unit appeared as a fleeing raider. It now uses the catalog name Носильщик in combat, the plan and the countdown. The same change identifies Сборщик in the earlier night encounter. Both use the existing intercept ring from placement through the deadline. No change to unit resources, target indexes, time limits, debt or rewards.

Gart's eight-gold option now checks which benefits are missing before resolution. With transport, the caption reports the rescue only. With rescued carters, the cart arrives without a repeat boarding scene or passenger shadows. With both facts, payment is unavailable and stay retains focus. The pre-choice state controls presentation only. No new save fields.

## Reproduction

Linux Godot 4.7.2 headless, fixed 60 FPS. Use boosted profiles from X. Choose a card, restart via Continue and block the temporary save path at resolution. Verify rollback, release the path, retry and restart. Repeat event input during travel. All four profiles restored XI history and offered act2_sealed_granary and act2_detainee_yard at XII.

| Path | Gold | New fact |
| --- | --- | --- |
| Evacuate with transport | 32 → 24 | carters_safe |
| Stay | 70 → 70 | stand_with_carters |
| Intercept before 9 seconds | 20 → 29 | grain_kept |
| Force clock to 9 seconds, then win | 48 → 57 | none |

The missed intercept is a controlled expiry. The gate test separately resolves earlier wagon seats and ditch hire, checks all ownership combinations, and samples the cart, passengers and shadows at 0, 3.8, 5.5 and 8 seconds. No Windows visual pass.

Next verify XII with and without a guide. Check the granary medic, then confirm the single XIII boss offer and preservation of deserters_left and transport.

7,369 checks passed across Southern Road (3490), production save (391), event choices (2071), gate travel (896), intercept (48), diversity (270) and enemy roles (203).
