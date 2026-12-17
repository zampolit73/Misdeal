# Travel 2.27 · Continue and backup retention

## What changed

On 941c632 the manual pause checkpoint cached a timestamped Table snapshot. The half-second check removed the timestamp and omitted the reward phase. Even without a player action, those two signatures disagreed. The next write copied the current slot over the distinct backup. A fresh process also started with an empty key and wrote the same settled slot on Continue.

The pause menu now uses one comparison including scene, phase and run identity, excluding saved_at. A cached match skips disk access. On an automatic cache miss the validated Act I slot can satisfy the checkpoint without rotating the backup. Invalid files remain protected. Explicit saves and the independent Act II writer retain their existing paths.

## Reproduction and verification

Godot 4.7.2 Linux headless. The pause regression stores 23 gold, changes the balance to 37, saves via the pause button, resumes and advances the timer. Before the patch both files held 37. After the patch the main slot retained 37 and the backup 23, even after clearing the cache. A blocked temporary path left the old bytes and key intact. Removing the obstruction let the next tick persist the held card while preserving the old file as backup. A separate controlled reward probe changed only the phase from normal_loot to bonus_upgrade and verified both phases on disk.

Three consecutive fresh processes opened the same profile through Main Continue. The first legitimately consumed the seal refusal line. On the original build the next two idle visits rotated both files again. On the revised build both SHA-256 hashes stayed unchanged after the first visit.

## Which cards are fixed?

Start as Knight using the Act I control driver with recruit and assault. Hold the first marked card. Let the Table settle for 70 frames at 60 fps and copy the isolated profile. Start each replay in a fresh process with that profile and press Main Continue. Compare the two displayed button IDs, seal visibility, refusal count, hold ID and due slot. Take the partner and continue until the promised card returns.

| Seed | Saved hand in order | Held | Return |
| --- | --- | --- | --- |
| 32428 | Bone Swarm / Grave Crossfire | Bone Swarm | IV |
| 32447 | Candle Seller / Cursed Armory | Candle Seller | VI after mandatory V |
| 32462 | Borrowed Boots / Bone Patrol | Bone Patrol | V |

Each build ran two original-seed loads plus one with seed +127 per slot. Both builds also repeated the 32447 slot three more times at 32574. All 24 reads preserved the displayed pair, mark removal and promised card. Only the consumed pending dialogue and its detail changed at the initial Table. Each protected card returned once. All original-seed pairs agreed. In the repeat controls at 32574, the later VI neighbour varied between Black Crossing and Black Lantern Road even within a build. These were hidden draws. The spread does not show future identities. The result does not establish deterministic future hands, nor does it justify changing the random stream.

The campaign drivers were isolated diagnostics. The permanent GUT regressions are in test_pause_menu_visual_v1.gd. No Windows session or native visual comparison was performed.

Godot 4.7.2 headless GUT passed 587/587 tests across 101 scripts (114,460 assertions). The main group reported 26 warnings. The art correction suite ran separately for memory isolation and passed 11/11, included in the total.
