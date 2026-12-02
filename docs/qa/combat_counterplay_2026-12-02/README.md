# Combat Counterplay 1.1 — Last Bell · 2026-12-02

**Base:** `fe5910fa85c41391147436ab1afe8cd860f05190`, Godot 4.7.2.stable.official; actual Battle scene at fixed 60 FPS, isolated XDG profile, seed 29100. New production changes are preparation copy only. No revised AI, stats, placement defaults, enemy roster, assets, progression or save schema. Not a blind playtest or proof of general balance.

## Matched experiment

Same healthy bare fixture, oath 0, no Jack, story facts or upgrades. All three protagonists; recruit remaining roles in Knight/Ranger/Mage order; solo, duo and trio; both authored enemy formations. Default placement or an experimental valid deployment inside the existing draggable regions: Knight (480,367), Ranger (264,336), Mage (264,402), each clamped and checked for overlap. The alternate lineup is only a dev input, not a new default. Every battle resolves normally, with no injected damage or healing. Trace listens to existing attack/damage/heal/death signals. Out-of-range, waypoint and alive time are fixed-frame estimates including hit-stop, not a measure of damage or guaranteed attack availability. The runner logs actual clamped start positions, distinct enemy identities, terminal pre-recovery HP, damage, heal, attacks and deaths. Values in CSV rounded to three decimals; first_attack -1 = no attack.

| Policy | Default | Experimental frontline | Total wins | Terminal aggregate HP among wins |
|---|---:|---:|---:|---:|
| Nearest Assault | 18/18 | 18/18 | 36/36 | 32.5–81.1% |
| Hunt/support | 0/18 | 0/18 | 0/36 | — |
| Mixed: Knight Assault; ranged Hunt explicit common healer | 9/18 | 5/18 | 14/36 | 2.5–81.1% |
| Front then Hunt: all Assault first; ranged switch at 6 s | 18/18 | 18/18 | 36/36 | 27.5–81.1% |
| Mixed direct: same targets, ranged use Assault/support | 7/18 | — | 7/18 | 3.8–81.1% |
| Direct focus: all Assault with same assigned healer | 2/18 | — | 2/18 | 8.4% |
| All Hunt with same assigned healer (Knight-led, formation 0) | 0/3 | — | 0/3 | — |
| Classic Hunt (Knight-led, formation 0) | 1/3 | — | 1/3 | 76.2% |

**186/186 resolved**: 114 default (6 additional focus/classic diagnostics), 72 experimental deployment. [Case results](cases.csv), [1116 per-actor records](actors.csv). Default was repeated after adding advice, frontline before (only copy changed). Initial pilot, rejected overlap fixture, and repeated staged pilot omitted. In mixed solo Knight, policy becomes Assault; solo ranged still Hunt; report does not interpret those as combined role synergies. Both winning policies can lose a hero, and a fixed six seconds is not an optimized universal timing. Mean terminal HP default Assault 64.1% vs staged 62.2%, experimental 55.2% vs 54.1%; staged is a viable option, not a stronger strategy in this sample.

### Cause and decision

Knight-led trio default formation 0: Assault first two deaths are enemy raiders at 2.717/4.183 s; Mage attacks at 1.283 s (5 total). Hunt: Mage dies first at 4.533 s after one attack, Knight first attack at 12.283 s and only two attacks; total enemy healing 66 vs Assault 36. Mixed: Mage dies at 4.483 s without attacking. Removing Hunt steering while keeping assigned focus (mixed_direct) still loses this trio and 11/18 mixed cases overall; assigning one target alone doesn't solve access to rear targets. The mechanical risk is spending attack time pursuing protected support instead of eliminating close attackers. Existing target-lock, explicit intent and local steering remain deliberate; do not assume all Hunt failures are bugs, or that the current pathing is globally correct.

The existing sequence I Assault/Nearest (6 s for ranged), II Hunt/Support (ranged; Knight remains Assault) gives the player a viable alternative. Since both simple and staged policies win here and default formation outperforms experimental across mean health, don't change AI or default placement solely for this one fight. Immediate Hunt should retain its risk; communicate it. Expose a short authored encounter hint + optional detail tooltip in existing Command Ribbon, change Last Bell status copy and Hunt description to explain target commitment. No automatic assignment, no new UI controls. Leave other encounters' advice empty, reset/target fallback notice takes priority, wave intermission suppresses first-wave advice.

## Reproduction

From a clean current-main working tree with Godot imported:

```sh
for hero in knight ranger mage; do
  for formation in 0 1; do
    plans=assault,hunt,mixed,mixed_direct,direct_focus,front_then_hunt
    if [ "$hero$formation" = knight0 ]; then plans="$plans,focus,classic_hunt"; fi
    XDG_DATA_HOME=$(mktemp -d /tmp/misdeal-combat-audit-XXXXXX) godot --headless --path . --fixed-fps 60 --script res://scripts/dev/combat_gameplay_audit.gd -- act1 29100 last_bell "$plans" "$formation" "$hero" default
    XDG_DATA_HOME=$(mktemp -d /tmp/misdeal-combat-audit-XXXXXX) godot --headless --path . --fixed-fps 60 --script res://scripts/dev/combat_gameplay_audit.gd -- act1 29100 last_bell assault,hunt,mixed,front_then_hunt "$formation" "$hero" frontline
  done
done
```

Regression: production planner 22 encounters + party sizes + special/classic + wave handoff, including hint scope, fit in 401 px, no automatic order changes and reset message precedence: PASS. Act II Sealed Granary and Three Stone Knocks 12/12 actual battles resolved; all victories, wave II exercised in stones; [results](act2_regression.jsonl). GUT planner 12/12; incidental full suite on sparse checkout 411/420 (five missing excluded archive QA-JSON fixtures, four failures in dossier/reference, living-arena parity and victory layout; not independently re-baselined in this run). Full gate NOT PASS. Existing exit ObjectDB/resource-in-use warnings remain; native Godot F6 text/readability and sound review still open. No display/export/license-release clearance. Next: measure recruitment incentives across realistic progression; preserve solo viability and Gart. The Last Bell experiment is complete; not a claim that global Hunt counterplay has been solved, or that 36/36 represents population win rates.
