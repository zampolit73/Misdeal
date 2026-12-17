# Travel 2.54 · Two Captains Yard

The banner's attack interval effect ended correctly, but the banner death label remained visible throughout the next wave. At intermission the same label now projects the two incoming crossbowmen's opening targets using the classic nearest-ally lookup. It refreshes with the existing 0.12 s briefing timer and hides at wave start. Both planning views identify the reserve. No combat, AI or save changes.

## Verification

Godot 4.7.2 Linux headless. Use the production campaign smoke fixture index 1 without relics or Jack, seed 2. Take the first card and first enabled event option through IX, using controlled victories. Choose Two Captains Yard on X. Reopen the checkpoint with 71 gold, Knight 232.5 HP and Ranger 142.5 HP. Run both waves live with Assault and both heroes explicitly assigned to the banner in wave I.

- In all six runs the shield interval changed from 1.15 s to 0.92 s and back to 1.15 s on the banner's death while the shield was alive. The link and buff tables cleared. The wave break retained the same save and removed the old target references.
- Leave positions unchanged and both heroes on nearest. Both crossbowmen selected Ranger. Both heroes selected the nearer shooter.
- Put Knight at (400,406) and Ranger at (400,334). Use nearest for Knight and farthest for Ranger. The near shooter selected Knight, the far one Ranger. The heroes locked separate shooters.
- At 30, 60 and 120 Hz each setup matched the preview for both opening targets (12/12). All six ended on the next offer at 87 gold. These are observed opening choices, not a guarantee about later attacks.

Southern Road 3518/3518, enemy roles batch 2 327/327, campaign save 484/484. Tests cover movement, label widths, aura cleanup and preview removal. No Windows visual pass.

Next inspect Burning Hay. The catalog describes another shooter while the reserve is a firepot thrower. Check the actual card text, formation hint, 72 px splash boundary and warning lifetime.
