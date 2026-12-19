# Travel 2.79 · Gart and Jack melee contact

During wave two the projected attacker closes part of the visual gap during approach or windup. The attack signal locks the victim for the short follow-through. Separate rest offsets prevent accumulation. No changes to simulation, cooldown, range or damage.

[Linux Godot 4.7.2 A/B](https://github.com/zampolit73/Misdeal/actions/runs/50476120160) on 9ec93a2 versus 1470d2e. Review seed 713, Jack with all heroes in KRM, RMK and MKR order. Clear wave one by controlled damage. Record the next 270 frames per order at 1280×720 and 30 fixed FPS. All 6480 actor rows matched by position, HP and target role. Jack coverage at least 30% remained 4, 0 and 0 frames respectively.

At each attack sample every other pixel above 0.6 alpha on the rendered forward side (at least 24 pixels from origin toward the target) and the target sprite. This approximates silhouette contact, not exact blade or jaw geometry. Across 17 Gart strikes the largest gap fell from 42.47 to 2.19 px. Across 11 bites it fell from 24.95 to 1.02 px. Ten gaps exceeded 10 px before, none after. Reviewed the KRM axe at frame 95, RMK bite at 109 and MKR bite at 50.

Southern Road 3604, campaign save 484 and enemy roles batch 2 338 passed. Both capture processes logged resources still in use at exit. No Windows check.
