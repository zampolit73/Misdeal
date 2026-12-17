# Travel 2.40 · Trap and book cues

The False Receipt leader now carries a floor ring during deployment. The arc follows the original nine-second combat clock and clears on death, timeout or battle end. The snare notice counts down to arming and names the affected hero with speed reduction and remaining time. Both cards explain the hazard or objective in advance. The ellipse helper previously used by the scout now lives in the common battle script. No change to target selection, rewards, damage or simulation timers.

## Verification

Godot 4.7.2 Linux headless, base ef537cc. Fork the boosted party from Travel 2.39 after buying Shieldbond (19 gold) and after leaving the market (37). Play each VI encounter with the formation order at fixed 60 FPS. Block the result write twice via the slot's temporary path. Retry and reopen from the main menu in a new process.

- Both snare runs armed at 1.20 seconds. The Mage entered the ellipse at about 1.87 and 1.73 seconds respectively, triggering one slow at 0.55 speed. The role suite separately forces entry when necessary.
- Both receipt runs won before the deadline. The marked actor was the leader. The book and outcome persisted after interrupting travel. Controlled death signals at 8.99 and 9.00 seconds separately verified acquisition and loss, including the later book option.
- With the Knight in formation at about 149.8 units, the Ranger guard calculation on a 100-point probe returned 88 with the relic and 100 without it. This measures the guard calculation, not aggregate battle damage.
- All four runs awarded nine gold once and reopened Three Stone Knocks / River Healer with 28 or 46 gold.

| Suite | Passed |
| --- | ---: |
| Southern Road deck | 3465/3465 |
| City deck and book boundary | 824/824 |
| Campaign saves | 391/391 |
| Enemy roles batch 2 | 324/324 |
| GUT market, favors, relics and saves | 36/36 |

Some abrupt driver exits logged live resources. Headless checks verify node state and timing. Windows rendering, floor contrast and physical input remain unverified.
