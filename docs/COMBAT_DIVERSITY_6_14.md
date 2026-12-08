# Last Battery 6.14 — correct native boot scope; canonical native review driver

2026-12-08 · branch art/battery-role-concepts · staged only. No art, combat rules, save schema, RNG, normal loader or live deck changes.

## Reproduced, not a gameplay failure

Independently downloaded all four raw native ZIPs from [6.12 exact CI](https://github.com/zampolit73/Misdeal/actions/runs/48038298486) and [6.13 exact CI](https://github.com/zampolit73/Misdeal/actions/runs/48039816968), matched published digests and revisions, reran reserve and strict loader (nonboot) verifiers: 4/4 reference runs matched, 220 checks, 28 actual viewport presses, 24 native captured stages, clean exits and no engine diagnostics. Boot verifier reproduced FAIL in all four: `native: cold transition outside boot scope`. Each had 38 transitions, all synchronous preparation <=0.786ms, but two real Main Continue roundtrips had boot_prepared=false because Main was absent from the allowlist. Those transitions were 0.124–0.183ms, so not a timing violation. Native before-frame boot work was 1.412–2.184s, static delta 13,252,482–13,252,538 bytes; background request waits up to 91.256ms. These are not whole-startup, peak RSS or frame-time claims.

Add exactly Main to the native campaign path list (13 roots), mirror in strict verifier; no waiver for missing/late/unprepared destinations. Staged four roots unchanged. New native canonical driver route uses same four roots (Main in this route is mounted directly by the driver; actual Continue button routes into its target). Existing "1" debug path and normal F5/F6 untouched. Isolation uses exact script, debug, renderer, disposable profile and boot opt-in, plus explicit native flag/capture directory before any sentinel writes.

## Actual canonical visual/input CI

New `battery-registered-native.yml` executes the same registered driver and four outcome cases on real X11/Godot 4.7.2 @1280×720, not the guarded campaign's temporary battle. QA setup remains synthetic VI/VII, not a natural draw. Gameplay captures Table with candidate card, preparation, actual outcome, reward/resume/after or refusal/last deal. For every floor warning/bolt actually captured, preserve PNGs; a resolved win bolt requires both first warning and discharge frames. Menu Continue, card choice, Start, victory Continue and reward use window-pointer positioning plus viewport click dispatch and verified actual button signal, not pressed.emit() on X11. Reward and loss resume can legitimately render the same checkpoint. PNGs/raw logs, exact 23/23/21/13 outcome checks, scene paths, startup, strict engine exit, pointer/action sequence and capture hashes are verified. User human art acceptance is separate. Native CI pending; no claim of native PASS for new path yet.

## Regression

- Local final Godot 4.7.2 actual headless 4/4 / 80/80, no leak or engine errors; 15 preparations 0.113–0.579ms, async waits 2.910–24.561ms; startup operation 1.301–1.595s, static delta 42,406,407 bytes.
- GUT 7/7, 88 assertions incl Main external-script roots and exact new X11 gate. Python verifier tests 3/3 covering four synthetic cases, wrong pointer, missing frame, wrong renderer, leak, missing Main and false-prepared Main. Synthetic verifier tests do not count as native evidence.
- [Raw artifact IDs, digests, receipts and local recheck](qa/combat_diversity_614/native_scope_evidence.json).
- Next: inspect independent new native boot and canonical CI. Native card artwork and owner review still pending, plus production loader/first visible startup/frame/peak memory, old save compatibility and natural draw, legacy licensing and separate #162 gate. Do not merge or activate live deck.
