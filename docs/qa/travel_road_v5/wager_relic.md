# Travel 2.29 · Death Wager relic recovery

Godot 4.7.2 Linux headless on 5a63b6a with this patch. The focused run passed 51/51 tests in seven scripts with 2,426 assertions. The two new cases in test_q02_outcome_save_guard.gd use the production save service and reward scene with isolated files, a controlled victory, Knight plus Mage and an eligible Ash Chalice. They use Continue through the service, fresh archive instances and a navigation probe. They do not simulate an entire fight or a Windows restart.

- Block the slot temporary path, press the relic twice, then retry while still blocked. The old wager stays readable, no receipt or archive discovery appears and navigation waits. Unblock and retry. The backup retains the wager, the receipt names the granted relic, the disk archive contains one discovery and double dismissal routes to Table once.
- Block only the archive temporary path. The run commits and the receipt appears. Close before dismissal, discard the in-memory archive, unblock and load the saved Table. Continue reconstructs the discovery. Two visits retain one relic, one resolved card and no completed run history. No reward or schema change was needed.

## Burning Hay and CI

Passing TEXTURE to a sampler parameter raised two custom_samplers errors in the headless compiler. Keep sampling in fragment and pass only coordinates and mask from the helper. The isolated shader probe now reports both uniforms and zero errors. Act II production save smoke passed 373/373 checks without shader errors. Cleanup still logged two live objects and one resource at exit.

An independent Mesa llvmpipe GLSL comparison used the original 1280×720 plate, both motion modes, nearest and linear filtering and elapsed times 0, 0.38, 1.07, 3.4 and 6.3 seconds. The fragment bodies ran with equivalent UV and sampler bindings. All 20 RGBA pairs matched exactly. Rows from 290 down matched the source. This is an offscreen shader comparison, not a native Godot screenshot.

[PR smoke on the parent](https://github.com/zampolit73/Misdeal/actions/runs/50004426607) hit exit 124 during the final wager tests at 240 seconds. Allow 420 seconds for GUT while retaining all cases, collection and summary assertions and the 45-minute job limit.
