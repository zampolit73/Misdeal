# Misdeal — Combat Diversity 1.0

2026-12-06. User approved starting the expansion after discussing boring combat
and limited enemy variety. This is a staged design backlog, not final card-art
approval. Preserve I–XII + XIII, the two-card deal, the tactical autobattler,
canonical bosses, existing approved illustrations and campaign UI. Do not add
undead to Southern Road. New encounters must earn a slot through a DIFFERENT
decision, not a reskin, HP sponge or additional mandatory battle.

## Planned first batch: eight different encounter identities

Proposed scope (+8 regular possible encounters; 4 I + 4 II, not additional
resolutions). Candidate second batch +4 only after review. Tier/rosters/stats
are design hypotheses; no insertion into the production registries yet.

| Act / tier | ID (working) | Place + main enemy identity | Tactical decision and counterplay |
| --- | --- | --- | --- |
| I / early | cursed_kennels | Караульная псарня, ruined military kennels; original bone hound + undead handler | Fast lunges on a marked exposed hero; intercept or avoid sending ranged hero alone. No unavoidable backline hit; warn before lunge. Not Shepherd whistle reprise. |
| I / mid | cursed_armory | Проклятая оружейная, forge/weapon racks; empty living armor + dead armorer | Slow telegraphed sweeping attack with long recovery; separate heroes/use range, alternate targeting of protective armor. No mandatory melee class. Lore of animation is not yet settled. |
| I / mid | shattered_chapel | Часовня разбитого витража, light on bare floor; blind chapel servant | Alternating visible light zones; time the move/position or focus the source. Do not repeat resurrection or existing Last Rite. |
| I / late | last_battery | Последняя батарея, castle siege platform; dead siege crew and watchmen | Lane line-up vs split depth and focus. Lock warning geometry, hit only current occupants, cancel if crew dies. QA pilot below. |
| II / early-mid | caravan_camp | Караванная стоянка, horse pens and carts; mounted raider | Charge from marked lane, recovery window; no unavoidable knockback or horse-sized human. Requires genuinely new rider/horse animation and readable dismount policy. |
| II / early | abandoned_orchard | Заброшенный яблоневый сад, stone walls/fruit rows; slinger and ambusher | Short-range mobile harassment and approach from separate angles; protect vulnerable hero, prioritize slinger. Avoid generic scout recolor. |
| II / mid | weavers_yard | Ткацкий двор, cloth on racks; net thrower + heavy clubman | Thrown net locks a visible patch; temporary movement reduction, follow-up pressure from melee. Spread initially or prioritize thrower. QA pilot below; real clubman/throw animation not ready. |
| II / mid-late | chain_ferry | Паром на цепи, red sail and docks; hook brigand | Telegraph a short pull and known reserve landing. Use a safe lane or intercept carrier; pull clamped to actual walkable deck. Not a repeat of the storm surge. |

Visual direction: original Misdeal pixel-art/painterly dark fantasy, borrowed
source references only from project-approved art, readable differentiated
silhouettes, native 1280×720 actual battle floor and 1× actor scale. Act I cold
castle, dead soldiers and occupation remnants; Act II warm road/faded crimson,
live deserters and bandits. Source/art receipt and user choice for new/replacement
card illustration (D143/D167/D168), individual sprites, Idle/Walk/Attack/Hit/Death,
matching actual contact and motion. Prototype art below is NOT a source candidate.
No published build or rights clearance.

## First pair — QA mechanics only

F6 QA Hub → И/II · БОЙ (or ВСЕ АКТЫ) → search diversity10.
- ПОСЛЕДНЯЯ БАТАРЕЯ · механика QA
- ТКАЦКИЙ ДВОР · механика QA

Choose party and formation; real preparation/individual plans/Start Fight.
F9 repeats selected route/formation (game RNG is not promised identical),
F10 returns. Victory/defeat returns via isolated result; no normal card,
campaign reward, relic or archive entry. No F5 routing, save or production
registry modifications. Temporary existing firing square / Two Uniforms plates
and same-act actor sprites, no new image generation or final assets.

Shared QA-only timed controller attached to the true Battle scene:
1. After 1.8 s active combat, nearest living hero to actual first enemy is
   selected (Jack is not the target of selection).
2. Geometry is locked for 1.3 s. Amber warning footprint matches actual
   (horizontal lane ±23 px clipped to floor, or net circle radius 48 px).
3. Resolve once against alive team-0 units inside displayed footprint. Bolt:
   1.7× actual compensated crew damage through BattleUnit.take_damage. Net:
   multiply existing movement multiplier by 0.55 for 1.6 s, zero direct
   damage. Restore exact preceding multiplier; no overlapping net cycle.
4. 0.2 s bolt impact / 1.6 s net recovery, then 3.0 s cooldown. Death of source
   before resolve cancels the warned hit; terminal result, exit or source
   death restore outstanding speed. Start only after actual combat is live.
5. QA header indicates warning/resolve/cooldown, net hit vs miss. Actual
   geometry is not final visual telegraph or animation; no VFX approval.

## Proof and next gate

- Local Godot 4.7.2 isolated copy: relevant runtime/QA catalog files checked
  against main 327c33e6d59d; local working tree is a copy of the previous
  session and relevant server hashes match (not a fresh full checkout).
- Test: `godot --headless --path . --fixed-fps 60 --script res://scripts/dev/combat_diversity_smoke.gd`
  in a new XDG_DATA_HOME. 12 actual natural battles (two formations ×
  three party choices for each encounter; Ranger solo Assault, Knight/Mage duo
  Hunt, trio Assault), plus controlled boundary tests on actual BattleUnit.
  Do not compare policy strength from different parties. Controlled tests
  check warning timing, one in-zone and one outside, death cancellation,
  no early hit, speed restoration, no campaign progress/save. Outcomes include
  defeats. Headless, not native/player feedback. [Rows](qa/combat_diversity_10/cases.json).
- Battery 4 wins / 2 losses, 16 actual resolved warnings, 19 affected units.
  Net 6 wins, 6 resolved throws, 5 affected units (one miss); 5–7 s mostly.
  Net does not create proven pressure yet; test paired inherited builds,
  movement duration and actual attack opportunity; explore melee follow-up
  without blanket stat inflation. Do not interpret natural 6 wins as balance.
- Next: matched plans + healthy/wounded relevant profiles in F6; then create
  2–3 meaningful original arena/card candidates per selected encounter and real
  new role sprites. Native 1× review for warning legibility, contact, scale,
  floor fit, and anti-slop. After approval integrate data-driven definitions
  in each act's registry, verify slot odds and save/resume; retain 12+XIII.
  Other six concepts require their own pilot before production.

Do not replace the ongoing 14.4 native/shutdown/release-rights evidence lane.
