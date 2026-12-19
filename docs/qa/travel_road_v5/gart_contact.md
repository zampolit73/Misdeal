# Travel 2.78 · Gart effect anchors

Use the rendered unit displacement for effects on the parent canvas, including projectile release and impact, damage numbers and sparks. Splash checks still use the original impact position. Outside Gart's second wave this displacement defaults to zero.

[Linux Godot 4.7.2 comparison](https://github.com/zampolit73/Misdeal/actions/runs/50472599936) on 5b4c6ba versus 5a5cedb. Seed 713, Jack and the reserve archer, controlled opening wave clear. At 1280×720 and 30 FPS capture 270 frames per order. Knight/Ranger/Mage, Ranger/Mage/Knight and Mage/Knight/Ranger had 34, 33 and 29 positive damage events on displaced victims respectively. All 96 effect origins agreed with projected positions at damage time. This checks effect anchors, not weapon edge animation. All 6480 serialized position, health and target records matched. Jack was at least 30% obscured for 4, 0 and 0 frames respectively in both versions.

Southern Road 3604, campaign save 484 and enemy roles batch 2 338 all passed. Capture processes logged resources still in use on exit in both versions. No Windows check.
