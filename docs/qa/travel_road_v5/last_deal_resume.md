# Travel 2.50 · Last Deal on resume

Main previously displayed identical Act II progress before and after paying for a rematch. It now distinguishes a pending choice from a paid retry. A restored combat card shows the actual payment below the formation action and includes it in the action's accessible name. The display uses the existing v4 paid checkpoint message, card phase and used flag. Keep that message compatible when localizing. Neither eligibility nor combat depends on the caption. No format or balance changes.

## Verification

Godot 4.7.2 Linux headless at fixed 60 FPS. Use the campaign handoff fixture with a solo Knight, index 1, 1 HP and an unused deal. Keep an older division record. Repeat with all relics removed via remove_artifact. Seed 34, take the wheel and lose to Two Uniforms in live combat. Restart the process at the offer.

- Fork each profile into payment and refusal. Block current_run.json.tmp with a directory before either choice. The pending snapshot, inventory, HP penalty and displayed price survived. Remove the obstruction and retry.
- Refusal ended both runs with no payment. Acceptance removed cursed_hourglass once or applied exactly 15 maximum HP penalty. Gold was unchanged.
- Restart both paid profiles again. Main showed the paid status and the restored card matched the payment text. Menu text fit 1120 px and receipt minimum height fit 139 px. Play both rematches to a second loss. No further charge or offer. Each archive held the earlier record plus a single record for this run.

Campaign save 405/405, Southern Road 3505/3505. Focused GUT suites for run save, battle results, Wizard Archive and combat report passed 38/38 (585 assertions). No Windows visual pass. The low-HP fixture verifies loss handling, not difficulty.

Next verify a won rematch followed by another battle. Check single reward, no stale payment caption, no new offer on later loss and one coherent archive entry across restart.
