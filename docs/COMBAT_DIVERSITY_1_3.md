# Combat Diversity 1.3 — Last Battery arena A/B/C

2026-12-06. Original visual review (D168). **Owner selected B — Artillery Gallery, 2026-12-06.** Exact plate retained; QA-only, no campaign promotion. Continuation of [1.2](COMBAT_DIVERSITY_1_2.md).

## F6 review

I / БОЙ (or all acts), search `diversity13`: original temporary mechanics baseline and three original background candidates:
- **A · Открытый бастион** — open rampart, slate sky, artillery supplies.
- **B · Артиллерийская галерея** — roofed stone gallery, arcades, cold distant landscape. Owner-selected B; different architectural silhouette from the open Firing Square and effective contrast against room lighting.
- **C · Батарея у пролома** — shattered defensive wall, rubble and broken equipment, more dramatic silhouette.

Keep the same party and either formation; actual planner, battle and visible locked ballista warning. F9 repeats, F10 returns. Existing crew/sentries remain temporary sprites; card art and role animation are not part of this pass. Candidates use static plates, never the source texture/motion mask from Firing Square. No change to canonical encounter data, ordinary stats, F5, campaign odds/slots, rewards, save behavior or approved assets.

[Exact original generation receipts, prompts and lossless masters](../assets/source_archive/combat_diversity_battery_art/README.md). All three runtime crops are 1280×720 lossless. Reviewed floor geometry against combat bounds (90,279,1080,163 in UnitsLayer coordinates, layer offset 20,96); unobstructed foot zone. Actual idle sprite frame/transform diagnostic composites (not engine framebuffer) reviewed in formation I, no new occluding scenery in the foot zone; compositing does not reproduce HUD, glow, world effects or animation. Owner art selection is complete; native 1× review (including warning legibility) remains open.

## Evidence

Local Godot 4.7.2 on relevant-source snapshot matched to `f508425bfc468be4a4d59ea1f4ca4b75ebfacb36`, not fresh full clone. Actual F6 launch, planner Assault, Knight/Ranger/Mage, seed 713, both enemy formations. Eight fights, **84/84**, **six exact mechanical matches** to baseline across starting/ending stats, HP, positions, bounds, winner, elapsed time, warnings/resolves/hits and cancellation; all eight wins. Formation I three resolves/six hits/12.67s, formation II three resolves/five hits/12.60s in each variant. Candidate plate exact resource path/size, actual actor textures, no inherited material, no reward/save/card, return to F6. Previous original pilot regression **148/148**, F6 **441 routes**, no parse errors. [Exact rows](qa/combat_diversity_13/cases.json). Existing 1.2 exact main CI passed [Combat Diversity](https://github.com/zampolit73/Misdeal/actions/runs/47682209908), [Godot smoke](https://github.com/zampolit73/Misdeal/actions/runs/47682209997), [Court/F6](https://github.com/zampolit73/Misdeal/actions/runs/47682209950). 1.3 exact main `56e6d988fb0711e62663fad40be09e649abe5390` passed [Combat Diversity](https://github.com/zampolit73/Misdeal/actions/runs/47685704297), [Godot smoke](https://github.com/zampolit73/Misdeal/actions/runs/47685704284), [Court/F6](https://github.com/zampolit73/Misdeal/actions/runs/47685704287); [rights preflight](https://github.com/zampolit73/Misdeal/actions/runs/47685704340): inventory 775/775 registered, 0 errors; strict release still blocked by 10 prior findings. Selection-label revision CI pending. Local graphical framebuffer unavailable; full Git-history license inventory not run in snapshot, seven new resource paths have exact registry hashes. No release rights clearance.

## Next

Use the exact selected B plate for further Battery work, retain temporary mechanics baseline and A/C for rollback. Native battle and warning legibility check still required. Do not promote to campaign yet. Original card alternatives and new distinct crew/guard role animation still required. In parallel scope of future sessions, prototype Abandoned Orchard (Act II slinger/ambusher with actual space/target decision); maintain 4+4 concepts, original I–XII/XIII and separate 14.4 lifetime/rights gate. No campaign promotion until native, tactical/balance, asset, slot odds and save/resume gates pass.
