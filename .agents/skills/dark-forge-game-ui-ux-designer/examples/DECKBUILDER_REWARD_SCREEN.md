# Example: dark-fantasy deckbuilder reward screen — UI-REWARD-001

**Example only:** invented original card names, hypothetical data; not an approved project feature or a completed game asset.

## Task

After battle player chooses one of 3 cards or skips **only if rules permit**. Primary objective: understand cost, effect and meaningful tradeoff without inspecting every card repeatedly. Assume PC mouse/keyboard and gamepad; GDD and art bible to confirm.

## Screen anatomy

```text
+--------------------------------------------------------------------+
|      THE LAST OATH                        [Run #][Currency]         |
|  Choose one reward. These choices are mutually exclusive.           |
|                                                                    |
|   +----------------+  +----------------+  +----------------+       |
|   |  CARD A        |  |  CARD B        |  |  CARD C        |       |
|   | Cost: [data]   |  | Cost: [data]   |  | Cost: [data]   |       |
|   | Icon/art       |  | Icon/art       |  | Icon/art       |       |
|   | Effect text    |  | Effect text    |  | Effect text    |       |
|   | [Inspect]      |  | [Inspect]      |  | [Inspect]      |       |
|   +----------------+  +----------------+  +----------------+       |
|                                                                    |
| [Details for focused card]                      [Skip, if allowed]   |
| [Select / Confirm]                  [Back / Cancel, if allowed]     |
+--------------------------------------------------------------------+
```

## Focus behaviour

Initial focus is center card (hypothesis, validate). Left/right moves among reward cards; focus glow is distinct from rarity border; inspect enlarges copy in a text panel, `Back` closes detail; confirm sends one choice event and locks only while awaiting game response; skip is navigable only if allowed. Controller must never require a mouse cursor. If no rewards or all choices locked, display state-specific recovery instead of empty modal.

## Example data contract

`rewards: RewardOption[]` and `canSkip: bool` from game state, not UI; card title/description by localization key; UI emits `request_choose_reward(reward_id)`; game logic replies `reward_granted(reward_id)` or `reward_rejected(reward_id, reason)`. Price and effect numbers come from GDD/game data. Do not create fake actual card balance from aesthetic mockup.

## Visual tone

Subdued bone/iron/ash surfaces and one emphasis accent, original engravings with a clean high-contrast reading panel. The UI should be dark-fantasy, but card text stays readable at the actual game size. The sample palette is a direction, not a mandated design system.

## Acceptance example

1. All visible options carry distinct highlight, cost and effect text.
2. Mouse, keyboard and gamepad have complete paths to inspect and choose.
3. Double confirm does not choose twice.
4. Cannot access skip if GDD prohibits it.
5. Long text or Cyrillic copy wraps without occluding buttons.

**Status:** `specified` only. No visual asset created, no engine integration or playtest performed.
