# Misdeal — Core Concept

## Pitch
A dark-fantasy roguelike played across a cursed tabletop. An evil wizard deals encounters from a deck, manipulates the run, and forces the player into dangerous wagers.

Combat is not direct-action combat. It is a compact tactical autobattler: inspect the enemy, arrange a small party, choose equipment or limited interventions, then watch a fast battle resolve.

## Design pillars

### 1. The table is the adventure
Cards represent encounters, locations, enemies, merchants, curses, rewards and choices.

### 2. Preparation wins fights
The interesting combat decision happens before and around the autobattle: who is actually in the party, placement, build choices, equipment, targeting rules and scarce interventions.

The player begins each run as one chosen protagonist class: Knight, Ranger or Mage. The other two archetypes are not granted automatically; they are people from the protagonist's previous life whose fates can be encountered, changed, recruited or permanently lost during the run.

### 3. Risk is self-authored
Dangerous cards can offer stronger rewards. The player should sometimes choose to make their own future run harder.

### 4. The evil wizard is the face of the game
He is host, antagonist and commentator. He presents rules, mocks mistakes, changes the table and gives the run personality.

### 5. Progress is the Fate Spread, not a world map
Act progress is represented physically on the cursed table as **РАСКЛАД СУДЬБЫ** rather than a node-map screen.

The twelve pre-boss resolutions occupy positions I–XII around an occult spread, while the Bone Warden is the sealed central card XIII. Resolved cards remain visible as the history of the current run. Rejected cards belong to the Wizard's discard, and the one held card has its own physical place outside the main ring.

The detailed spread may be inspected from the table, while the normal deal view keeps a restrained circular progress trace visible behind the live offer cards. Unknown future slots must remain genuinely unknown unless a later mechanic explicitly grants route information.

## Prototype combat
- Small battlefield.
- Player party can be solo, duo or trio depending on the replayed life.
- A solo hero currently receives HP ×2.2, damage ×1.9, attack cadence ×1.25 and movement ×1.10; a duo receives +50% HP and +45% damage; a trio receives +20% HP and +20% damage (Recruitment Incentive 1.0, provisional measured tuning).
- Encounter composition stays authored and fixed, but enemy pressure scales transparently with party size: solo enemies use 82% HP / 80% damage, duo enemies use 92% HP / 90% damage, trio uses the authored 100% baseline. Wizard Debt and Wizard Mark remain relative danger multipliers on top of that baseline.
- Units automatically acquire targets, move into range and attack.
- Clear health bars and readable targeting.
- Short fights.
- Victory and defeat states.

## First vertical slice
Intro -> choose protagonist -> cursed table -> cards can recruit/lose companions -> combat -> reward -> return to table.

The hard-roguelike party rule is part of the slice: a run may reach the final boss solo, as a duo or as a full trio.
