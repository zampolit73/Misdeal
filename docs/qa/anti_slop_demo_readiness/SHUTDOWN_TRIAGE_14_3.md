# Demo readiness 14.3 — Godot shutdown ownership triage

2026-12-06; source main `07e7b382d9e36e69c37f9b404cb7137432ce4459`; Godot 4.7.2. [Evidence: exact log SHA, markers, verbose leaked types, sample rows and CI artifact hashes](shutdown_triage143.json). Only QA scripts and diagnostic gate changed; production code, media, rules and saves unchanged.

## 14.2 CI verified

[Raw export run 47641654924](https://github.com/zampolit73/Misdeal/actions/runs/47641654924) SUCCESS. Original artifact 15983793817 SHA256 `5415a9a6f4408e3824e292323bb568d605335f58ee1845a1676987c21ca71f29` matches published digest; CRC and all 47 member hashes verified. D/E 926,624,968 → 877,525,777 bytes (−49,099,191); 5,802 common payload SHA matches. Independently reran both raw runtime checks and all 14 functional log gates, including all five V5 families and actual receipt. Terminal findings still OPEN in Forge, Ritual, receipt, Final Five and both acts. 14.1 Smart QA cancelled; [14.2 Smart QA 47641655039](https://github.com/zampolit73/Misdeal/actions/runs/47641655039) in progress at observation (do not claim completion).

## Isolate causes

- **Forge:** full source fixture consistently retained catalog scripts and one GDScriptNativeClass (4 objects, 3 resources). A bare catalog call or bare direct-V4 instantiation was clean; removing the two direct-V4 checks or switching to queue_free didn't remove catalog warnings. Deferred quit or wall drain alone also failed. Only replacing persistent QA preload with local catalog lookup removed all three script resource paths: repeat baseline 3/3 warned, candidate 3/3 clean; repeated candidate external on mounted E 3/3 clean. Preserve all 236 assertions.
- **Ritual/Relic:** verbose logs identify actual OGG/packet sequence/playback audio resources (not leaked scene nodes). Immediate/deferred quit remains variable. After route/overlay cleanup, return from the fixture coroutine and allow 250 ms real wall time while processing frames. Repeated Ritual and Relic 6/6 clean vs 4/6 immediate warnings; add the same bounded QA-only finalization to Forge. Report successful completion after drain, not before. No audio stop/asset or mixer policy changed. In the final exact scripts 2 source + 2 mounted runs per family, **12/12 clean**; same 236/1017/1407 checks each.
- **Blood Ledger:** original real route passes 4/4, but final restored Table starts a new deal; its WAV playback and RefCounted rc=0 objects appear in verbose shutdown. Wait for the actual last Table deal to settle using ordinary can_open_table_modal, then 250 ms real drain. Two final source/pack runs both 4/4, no audio resource errors observed; residual 10/11 objects remain OPEN (not a complete fix).
- **Campaign:** real source Ranger I ended in victory, II actual 126/126. Verbose residual 57 and 41 instances of RefCounted rc=0. Demonstrated a related minimal resource-loading trigger below; no claim that every campaign warning shares one cause.

## Loader reproduction, not a production workaround

`scripts/ci/travel_load_lifetime_probe.gd.txt` is copied outside the project to a `.gd` filename. It repeatedly loads the exact real Travel transition scene **without instantiating it, calling SceneRouter or playing audio**; releases the local resource reference and records Performance object/resource/node/orphan counts after each frame.

```sh
cp scripts/ci/travel_load_lifetime_probe.gd.txt /tmp/travel_lifetime.gd
godot --headless --verbose --path . --fixed-fps 60 --script /tmp/travel_lifetime.gd -- direct 24 res://scenes/travel/travel_transition.tscn
godot --headless --verbose --path . --fixed-fps 60 --script /tmp/travel_lifetime.gd -- threaded 24 res://scenes/travel/travel_transition.tscn
godot --headless --verbose --path . --fixed-fps 60 --script /tmp/travel_lifetime.gd -- subthreads 24 res://scenes/travel/travel_transition.tscn
```

Run each in a fresh isolated profile. Source direct: 12/24 iterations clean; both background variants: 12–13 terminal RefCounted rc0 warnings. Same actual mounted pack: direct clean, both background variants 13. In all source samples once the first resource was loaded, object count stayed constant to iteration 24, resources were identical to direct (88) and orphan node count zero. The simple independent empty Node scene control had no warnings in all 9 mode/count combinations (1/12/24). **The observed residual is dependent on the complex scene/load path, not proven an unbounded live leak.** Neither disabling subthreads nor waiting 250ms alone is established as a fix. Preserve the asynchronous production transition, which avoids blocking the native frame; investigate engine/dependency ownership and native shutdown separately.

## Gate and remaining risks

Strict `--require-clean` for Forge/Relic/Ritual: functional success plus no terminal diagnostic required; if recurrence, the JSON evidence records shutdown FAIL and job exits nonzero. Historical logs remain replayable without the option; other genuine observed diagnostics remain OPEN, not masked. 14 Python helper tests PASS. Revised QA scripts tested on source and actual E ZIP from unchanged runtime `56c2f53` as external fixtures; new embedded CI pending. No release or Windows/native/human acceptance. Next verify both CI statuses/actual evidence, then native F5/quit ownership and loader dependency isolation; no broad audio/gameplay changes solely to suppress warning. Ten unresolved release rights errors still block player distribution.
