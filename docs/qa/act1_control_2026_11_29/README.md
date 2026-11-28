# Act I — automated full-route control runs (2026-11-29)

Baseline: main `1fe7abaab4deb32478e46f341839f921841e9e8a`, Godot 4.7.2 Linux headless, real production scenes, fixed simulation step 60 fps. **Automated exploratory route evidence, NOT a native Windows/human visual playtest or balance win-rate estimate.** All three attempts reached a real RunEnd without injected victories, forced card pools, HP or companions. No gameplay modifications. Initial driver iterations stalled on the replaced reward controls, Fate milestone and merchant exit; resolved as driver omissions, not game softlocks. The final runs used dynamic resource loading after autoload initialization, separate real save/memory/archive files and the existing headless post-draw workaround. Three independent isolated profiles. No in-run reload or visual/audio playback measured.

## Reproduce

From a fresh Linux checkout with Godot 4.7.2 imports, one isolated user directory per role. The script refuses user-data paths outside /tmp/misdeal-control-*.

```bash
for spec in 'knight 29001' 'ranger 29002' 'mage 29003'; do
  set -- $spec
  XDG_DATA_HOME="$(mktemp -d /tmp/misdeal-control-XXXXXX)"     godot --headless --fixed-fps 60 --path .     --script scripts/dev/act1_control_run.gd -- "$1" "$2"
done
```

Policy: first available event over combat, otherwise first enabled offer; first enabled normal event/reward choice, prefer gold for a recruit at Altar/Camp/Well where possible for non-Knight; default per-hero plans and deployment, rest at camps, first available purchase then leave, refuse wager, accept Last Deal when offered. The seed is set before New Game; input policy and whole route logs are recorded, but rendering/resource loading frame counts are NOT wall-clock player pace. All three remained solo naturally, so these are not matched recruitment or difficulty comparisons.

| Hero / seed | Resolved cards | Boss | Actual fights (wins) | Last Deal | End |
|---|---:|---|---:|---|---|
| Knight / 29001 | 12/12 | Reached twice; lost twice at 17.8s | 5 (3) | Accepted | Defeat |
| Ranger / 29002 | 12/12 | Won in 15.4s, 97.56 HP at combat end | 4 (4) | Not needed | Victory |
| Mage / 29003 | 8/12 | Not reached | 4 (2) | Accepted | Defeat to crypt_guard on IX |

13 actual fights (9 wins), 32 travel visits including 24 event V5 visits across 16 unique event locations (all those event visits selected V5 at 6.6s); ordinary combat return uses legacy 4.0s road. Both I–XII routes got the real XIII offer; Ranger claimed one boss reward and ended 12/12. Knight/Mage accepted one real Last Deal and reached actual defeat RunEnd after the retry. All runs exercised real major upgrade+loot, camp IV, merchant VIII, fate milestones, and actual saved checkpoints; Knight/Ranger reached final rest and elite reward. No runtime script errors in the final gameplay pass; ObjectDB leak warnings on process exit in all three, 5 resources still in use on Mage exit (shutdown diagnostics, not an observed in-run crash). Profile save/resume, boss phase readability, audio/visual quality and duo/trio still NOT RUN.

Evidence: [Knight log](knight.log), [Ranger log](ranger.log), [Mage log](mage.log). Each includes chronological offered IDs, chosen card, actual UI actions, resolved party/HP/gold, fight durations/outcomes, travel route and summary.

## Triage

- **P0 routes:** no reproduced in-run progression/transition crash or softlock in these samples. Victory and defeat endings actually reached; not a general release clearance.
- **P1 HP price clarity (next focused correction):** Mage 29003 accepted the non-recruit Well gift at I: 176 → 66 HP. The card copy in whispering_well.gd says "-15 здоровья отряду" and names the next upgrade; the actual selected `mage_glass_heart` also subtracts 35 raw max HP and solo ×2.2 turns the combined -50 into -110 effective max HP. Later black_altar and additional costs left the Mage at 8.3 HP before the IX merchant/crypt. Exact effective max-HP change should be visible before confirmation, including the associated upgrade, not merely the unscaled party delta or title. Inspect actual 3/4-card content layout, then implement a presentation-only accurate risk indicator; preserve every approved card/art/rule. Verify solo/duo/trio and min-HP floor. Do not infer the upgrade itself is imbalanced or remove the cost.
- **P1 tactical balance hypotheses, NOT established:** Knight dies twice to XIII with default plan; Ranger wins; Mage runs out of health. Routes and builds differ, bosses may have different reckoning profiles, all samples solo, default deployment; no win-rate extrapolation or difficulty tuning. Next targeted matched encounters/real recruitment tests if needed, followed by actual human F5 feedback.
- **P2 shutdown diagnostic:** investigate only if runtime memory growth or normal exit defect reproduces; do not treat headless forced cleanup warnings as proven gameplay crash.

Native integrated full-human F5 audit remains open; do not count the three automated runs against that requirement. No production change made.
