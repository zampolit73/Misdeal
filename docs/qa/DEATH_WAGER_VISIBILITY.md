# Death Wager · Act I combat visibility

16 December 2026 · [Native comparison and GUT](https://github.com/zampolit73/Misdeal/actions/runs/49651405542) · [Pair data](death_wager_visibility.csv) · [Candidate and replay driver](https://github.com/zampolit73/Misdeal/tree/6faeede1b0e591236613dd3093f410555ed8b930)

## Campaign change

Hunt sends the heroes past the Crypt Guard toward two archers. Two Bone Thralls then converge on the party in the same narrow space. Give them opposite approach offsets of (−10, −54) and (−10, 54) in the existing 2.5 presentation stage. These offsets ease toward contact. The guard keeps its central approach. Draw depth, strike poses, impacts, Jack’s outline and readouts use the same projected positions. The regular F6 card retains the earlier presentation. Combat positions, orders, reward logic, saves and art assets are unchanged.

## Visibility in 33 matched fights

| Plan | Live samples | Prior | Updated | Longest consecutive run in samples |
| --- | ---: | ---: | ---: | ---: |
| assault | 3588 | 105 (2.93%) | 20 (0.56%) | 39 → 5 |
| hunt | 2732 | 571 (20.90%) | 1 (0.04%) | 41 → 1 |
| staged | 2593 | 709 (27.34%) | 3 (0.12%) | 54 → 1 |
| all | 8913 | 1385 (15.54%) | 24 (0.27%) | 54 → 5 |

Every third live tick at 60 Hz, compare the visible living sprites in display order, using a two-pixel grid and alpha ≥ 0.5. Count the sample once if any actor loses at least half its silhouette to other living actors. Per-role totals can include multiple actors in the same sample. This estimate excludes effects, captions and scenery. Longer battles contribute more samples.

- With Hunt the Knight-led trio went from 41.13% to 0.00%. The Ranger-led party of four including Jack went from 25.37% to 0.00%.
- 25 pairs improved, 8 tied and 0 increased.
- The highest remaining rate was 4.59% with pack / assault. The longest remaining run was 5 samples (about 0.25 s) with pack / assault. In this pair 18 affected samples involved Jack and two involved the Knight.

## Mechanics and consequences

All 33 pairs matched on initial lineup and stats, first hit, first enemy damaged by the party, damage counts, incoming HP lost, outcome, elapsed time, gold, debt flags and sampled duration. Each tick trace covers simulation positions, HP, survival, active target, hit stop, attack interval and cooldowns for attacks and support. The hashes also matched for 6,768 recorded attacks, damage, healing and sound requests. The dummy audio driver does not check the audible mix.

The fixtures produced 3 victories and 30 defeats per version. Every first loss opened Last Deal in run state. Offered relic IDs matched in 5 cases, with 25 using the empty ID for the HP fallback. The test did not accept the deal or measure the HP charge. After the upgraded Mage and Ranger won with Assault, the driver pressed Continue in both versions. Both showed Death Wager with +60 gold, Scar Seal and the bonus upgrade. The gold and debt state matched. The driver stopped before selecting a reward. The two basic party wins (pet and pack on Assault) were checked at the result screen only.

GUT passed 547/547 tests with 113,942 assertions across 101 scripts. There were 25 numeric type comparison warnings and one cleanup warning in test_build_relics.gd. The two existing campaign tests now check stage activation, approach assignments and ranged attack poses on Death Wager alongside controls.

## Reproduction and limits

Run the workflow at 6faeede1. For the control it restores the two production battle scripts from c8f5832. The later 66f3863 change replaces Armory and Laboratory backdrops and has no edits to these three tested files. Use a fresh Linux profile per case, Godot 4.7.2, Xvfb, GL Compatibility, 1280×720, fixed 60 Hz and seed 713. The Hunt recordings capture every third tick for the first 13 seconds or until the battle finishes. CI artifacts have a 14-day retention period.

Each order preset runs with nine basic parties and two progression fixtures. Basic parties are Knight, Ranger and Mage solo, Knight/Mage (duo), Ranger/Mage (scouts), Knight/Ranger (line), Ranger/Jack (pet), Knight/Ranger/Mage (trio), and Ranger/Knight/Mage/Jack (pack). For the two progression fixtures set eight cards resolved and the three ordinary upgrade tiers claimed.

- ritualist leads with Mage alongside Ranger. Apply Glass Heart, Wildfire and Overload, Blind Quiver, Cracked Focus and Cursed Hourglass, a danger mark and −15 party HP.
- veterans leads with Knight alongside Ranger and Mage. Apply Cleaver, Executioner, Iron Oath and Mourning Knot.

These are isolated prepared campaign battles at one seed. The counts cannot establish campaign win rates. Custom deployment, other upgrades, Windows playback and a full run through the wager were outside this comparison.
