# Travel 2.74 · Gart XIII

The opening shield and crossbow reuse paired targeting. Deployment identifies whether Gart arrives alone or with a crossbowman using the actual wave roster. In wave two the notice follows Gart's current target and names other living allies inside the target-centred axe radius. The reserve shooter remains visible independently. No changes to art, targeting, damage, balance or saves.

## Verification

[Linux headless Godot 4.7.2](https://github.com/zampolit73/Misdeal/actions/runs/50263640006) on 710eedd based on 4b100c5. Probe and workflow remain on qa/gart-274. Southern Road 3604/3604, campaign save 484/484, enemy roles batch 2 338/338.

Use the deck review, three heroes, seed 713 and the XIII card. At 30, 60 and 120 fixed FPS exercise both opening death orders with and without deserters_left. Apply controlled damage to reach regrouping, start wave two and place allies at 72 and 73 pixels from the actual target. The first is included. Moving that ally away clears the warning. At 50% health the rage label appears. With a reserve shooter, test both death orders. The shooter retains its own target when Gart falls first. All 123 probe checks passed. No Windows visual review or balance assessment.
