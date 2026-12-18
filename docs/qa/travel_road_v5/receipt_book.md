# Travel 2.72 · False Receipt

Both enemies share a shield resource. Bind the leader and guard using the encounter's distinct name overrides. The ring belongs to the leader. The caption previews the guard's target and follows it in battle. A timely kill now explicitly requires victory before the book is awarded. No changes to rules, rewards, art or saves.

## Verification

[Linux headless Godot 4.7.2](https://github.com/zampolit73/Misdeal/actions/runs/50261724103) on d215c87 based on 491b77b. Probe and workflow stay on qa/receipt-272. Southern Road 3601/3601, campaign save 484/484, enemy roles batch 2 338/338.

Use card 29 in deck review, seed 713 and three heroes. At 30, 60 and 120 fixed FPS set combat_elapsed after targeting, apply controlled lethal damage and resolve the fight through the route model. A win after killing the leader at 8.99 seconds awarded toll_book. At 9.00 and 9.01 the book was lost. Defeat after an 8.5 second interception gave neither gold nor book. Killing the guard first at 8.25 preserved the leader ring until interception and the subsequent win awarded the book. Each win paid nine gold. All 165 probe checks passed. No Windows visual review.
