# Misdeal — core concept

A dark-fantasy card-driven roguelike and compact tactical autobattler. An evil wizard hosts a cursed table, deals the world as cards, comments on the player's choices and offers dangerous wagers.

- **The table is the adventure.** Cards are places, encounters, enemies, merchants, curses, rewards and decisions. The player chooses when to accept greater risk for a possible greater reward.
- **Preparation wins fights.** Inspect authored enemy formations, position the actual party, build through upgrades and relics, set orders and targets, then resolve a short automatic battle with limited interventions.
- **The party is earned.** Choose Knight, Ranger or Mage as protagonist. The other two have their own fates and can be recruited or permanently lost. Solo, duo and trio can reach XIII. Party compensation preserves solo viability and makes recruitment meaningful. See [current implementation](PROJECT_STATE.md#combat-and-builds).
- **The Fate Spread is progress.** Twelve resolutions fill positions I–XII, followed by a sealed central XIII: Bone Warden in Act I, Gart in Act II. Resolved cards show the run's history, rejected cards enter the Wizard's discard and future slots stay unknown. Act I has one separate held-card position. Act II keeps its own road rules.
- **The campaign carries consequences.** Intro → protagonist → table → events/Travel or preparation and battle → reward → table. After authentic Act I victory, the surviving company and its build continue to [Southern Road](ACT2_SOUTHERN_ROAD.md) through the [campaign transition](qa/act2_gateway_handoff/CAMPAIGN_SAVE_V4.md).

For future narrative work, start with the [campaign story bible](CAMPAIGN_STORY_BIBLE.md) (author spoilers), [Act III outline](ACT3_GREAT_HUNT.md) and [two-phase XIII](ACT3_FOREST_KING.md). These are design notes only.

The live state is tracked in [Project State](PROJECT_STATE.md). See [Decisions](DECISIONS.md) for approved design and implementation constraints.
