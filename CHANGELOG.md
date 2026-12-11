# Misdeal — changelog

**Main Menu V4.5 — LIVE / owner approved (2026-12-11; supersedes all older menu candidate notes):** Owner approved the exact clean candidate and authorized integration. [PR #166](https://github.com/zampolit73/Misdeal/pull/166) squash-merged to main at [764fd81](https://github.com/zampolit73/Misdeal/commit/764fd81f2f5192a2ad88af8da1ca7ee070715f81). Verified canonical `scenes/main/main.tscn` now points to `scripts/ui/main_menu_table.gd`. Integrated PR [48745091381](https://github.com/zampolit73/Misdeal/actions/runs/48745091381) SUCCESS: 38 successful steps, one docs-only step skipped, actual GUT 515/515, real save/write/restart/new-game PASS, campaign, QA Hub, visual and battle matrix, Travel 72/72 routes. Earlier focused native 210/210 and route scenarios 5/5 remain valid. Original V2 script/assets retained for rollback; ordinary save and route services unchanged. Main push CI distinct from PR evidence; do not claim post-merge green until checked. Windows F5 manual acceptance and shutdown ObjectDB/resource diagnostics remain open. Owner action: git pull, F5, inspect menu, hover/click and Continue with existing valid save; no deletion of real saves. No more menu variants unless concrete defect. Next Gameplay 3.0: review existing F6-only Act II consequence/build pilots, retain false-default and seek gameplay acceptance before enabling proposed economy changes; do not repeat broad audit, Q08 packaging paused, Kennels 5.11 gated.

**Main Menu V4.5 integration candidate (2026-12-11):** V4.3 [48743731459](https://github.com/zampolit73/Misdeal/actions/runs/48743731459) SUCCESS 210/210, 4/4 state frames plus clean candidate, 0 failures, DEV 882/882, 8 prior warnings. Archive 16499184902 SHA256 32763cf71cd2f9f7bb9fd481c48492ac9f7e48fc7e5151176945f08eb632bfd6 verified ZIP CRC, revision 535454e, all 8 manifest hashes. Actual clean candidate_valid.png 1280x720 reviewed: full status, four distinct cards, no QA caption. V4.4 [48744113157](https://github.com/zampolit73/Misdeal/actions/runs/48744113157) SUCCESS, actual RUN_SAVE_NATIVE_PASS, RUN_SAVE_RESTART_PASS, NEW_GAME_MEMORY_RESET_PASS, MENU_CANDIDATE_ARCHIVE_PASS, successful Exit process after EXIT_REQUEST. Archive 16500791610 SHA256 1969a06039bda190557bd847ee05f371002f93185fdad8ab43527af99c040750, ZIP CRC, revision 8f7aaf7 and all 24 manifest hashes independently verified. ObjectDB shutdown warnings 2/24/8/7 and one resource error remain in routes; no lifetime-clean claim. Production-shaped integration branch feature/main-menu-v4-integration is based on exact main 9cfb2c7; copies verified QA blobs and provenance, omits two temporary workflows; only existing canonical main scene script reference changes to shared table presentation. Original V2 script and assets remain for rollback. Ordinary launch integration/PR CI and owner visual/Windows acceptance not yet verified; no automatic merge. No changes to save service, game balance or route logic. Stop new art variants and repeated broad audits; review exact frame, then merge only after owner visual approval and relevant integration checks. Q08 paused, Kennels 5.11 gated.

**Main Menu V4.4 route gate (QA only, 2026-12-11):** V4.3 native [48743731459](https://github.com/zampolit73/Misdeal/actions/runs/48743731459) was still in progress at last inspection; do not claim it green. Prepared a separate focused real-route gate using the existing native save/restart driver with an explicit allowlisted `table-candidate` mode. Actual Continue across separate Godot processes, new-game confirmation/reset and Intro, Archive arrival, and Exit through original Button signals; XDG data and save files disposable. Ordinary default test scene remains unchanged; no new gameplay/runtime/art files, no synthetic profile changes in candidate. Archive/Exit are route checks, not physical pointer-input validation. Existing route driver uses controlled event setup, not a natural run. New workflow pending, no promotion. Inspect V4.3 and route results once; if both green review clean frame and obtain owner art approval before connecting ordinary main. Main 9cfb2c7 untouched, Q08 paused.

**Main Menu V4.3 (QA branch only, 2026-12-11):** V4.2 [48742988460](https://github.com/zampolit73/Misdeal/actions/runs/48742988460) SUCCESS 175/175, 4/4 states, zero failures; DEV 882/882, 0 errors, 8 prior warnings. Actual archive 16500156429 SHA256 5bc8f0aa338ad03163b8877423045a676ffaa3b895b623e6cd79ab9f3e2b2e15, CRC, all seven manifest hashes and exact revision 476dfa8 verified independently. Actual valid frame reviewed: timestamp fully visible. V4.3 extracts exact table presentation into scripts/ui/main_menu_table.gd extending existing main.gd, with an unwired candidate scene scenes/main/main_table_candidate.tscn. Synthetic save/memory/archive initialization and QA caption stay in debug-only preview wrapper. Existing main scene, production routes and services untouched; no new art or gameplay. Native runner retains original checks and adds actual candidate scene opening on isolated empty/valid/corrupt profiles, singleton identity, byte preservation, focus/Continue, printed faces and clean valid frame. New run pending. After green review clean native frame and owner art approval; do not promote automatically. Full route transitions and Windows play remain distinct gates. Main remains V2, Q08 paused, Kennels 5.11 gated.

**Main Menu V4.2 (QA branch only, 2026-12-11):** V4.1 native [48733888161](https://github.com/zampolit73/Misdeal/actions/runs/48733888161) SUCCESS 168/168, 4/4 states, 0 failures; DEV inventory 882/882, 0 errors, 8 legacy warnings. Downloaded artifact 16495678117, SHA256 b74ed15682b1b71516e4702aceeb13a8e0f55ee2231f47bffbe6b843c607583b matches upload, ZIP CRC good, all seven manifest hashes verified and revision 2488669 exact. Reviewed four actual 1280x720 state frames: dedicated illustrations clear, confirmation readable; valid save timestamp clipped by bottom screen edge. V4.2 only flattens the preview status into a single line in y686..712 safe area, keeps all progress/timestamp text and warning color, adds native bounds/line-fit and valid/corrupt content assertions. Existing card art, hitboxes, motion, dialog and real save code unchanged. New native gate not yet verified; review corrected valid frame and obtain owner visual acceptance before production promotion. Main 9cfb2c7 separate integrated [48647358145](https://github.com/zampolit73/Misdeal/actions/runs/48647358145) SUCCESS 515/515 GUT, 508 F6 routes, Travel 72/72; all 11 triggered workflows green. Kennels 5.11 remains gated, Q08 paused; no claim of final release or Windows player acceptance.

## 2026-12-11 — Main Menu V4.1 (QA branch only)
- Add four dedicated menu illustrations and exact generated master with verified Git blob identities; retain printed title, original input, motion and save behavior. V4.0 native 144/144 passed; V4.1 native/owner review pending.

## 2026-12-11 — Main Menu V4.0 (QA branch only)
- Replace nested action plates with live printed titles and larger reused art; keep original interactions, add targeted native checks and fix preview workflow path filter. Native and artistic review pending.

## 2026-12-11 — Main Menu V3.9 (QA branch only)
- Contextual Wizard dialogue reacts to enabled card hover and keyboard focus; opening greeting and confirmation behavior retained. V3.8 native 94/94 verified; V3.9 focused checks staged, not yet run.

## 2026-12-11 — Main Menu V3.8 (QA branch only)
- Stage actual new clean canon-based background PNG and local motion masks; preserve live card actions, original logo and V2 production menu. Native and owner art review pending.

## 2026-12-11 — Native UI readability
- Fit complete party status in Southern Road active card; show actual HP projection first in upgrade reader. Native nine-frame review passed, no art or gameplay change.

## 2026-12-10 — Development health projection
- HP-changing development cards display actual before/after maximum HP, including existing modifiers and floor; full reader retains original effects and projection. Two focused tests passed; no gameplay balance change.

## 2026-12-10 — Direct Southern Road review
- F6 setup now offers five isolated control situations, with existing party and experiment controls and return to setup; 73/73 scoped checks. Ordinary campaign unchanged.

## 2026-12-10 — Road intercept consequence
- Optional F6 prior watchtower success extends Signal Horn intercept by two seconds; 27/27 scoped checks, unchanged ordinary campaign.

## 2026-12-10 — Granary tactical experiment
- Optional F6 granary alternate deployment with same enemy roster, stats, reward and art; 40/40 preparation checks, natural comparison pending. Default campaign unchanged.

## 2026-12-10 — Optional Act II build variety
- F6 protagonist/party size selection and opt-in protective market alternatives; no ordinary campaign change.
- Corrected candidate 06a6df0: 5/5 targeted Godot tests, 95 assertions; native UI verification pending.

## 2026-12-10 — Informed relic purchases and optional road consequences
- Merchant displays real remaining-stock maximum key savings and owned-relic interactions; 32/32 focused tests passed.
- Act II optional F6 experiment links three earlier choices to modest later discounts; 2/2 resolver tests passed, F6 toggle itself not separately validated. Normal campaign unchanged.

## 2026-12-10 — Travel action contacts
- Enable scoped mill repair and boat departure foley on the actual shared player; two native A/B gates and refusal pass. No change to approved visuals, route outcomes or duration.

## 2026-12-10 — QC-19 armor contact recovery
- Recover closely spaced Knight armor contacts with a 50ms recipient-specific minimum; no change to combat or other cue dispositions in the native pair. Hound vocal retained. Subjective audio review remains open.

## 2026-12-10 — QC-19 dedicated hound attack
- Use exact licensed recorded dog growl for Kennels Hound attack only, preserving mechanical role and other cues. DEV 0 errors and 10/10 focused GUT; normal-speed subjective listening remains open.

## 2026-12-10 — QC-19 shader provenance repair
- Register exact six already-live QC-17 shader sources and evidence; no runtime changes. DEV inventory pending; legacy release review unchanged.

- 2026-12-10 — Freeze continuation checkpoint: integrated 502/502, hound native A/B passed, hound import blocked by six unregistered live arena shaders; exact next action documented. No runtime change.

- 2026-12-10 — Integrated runtime 95317b2 passed 502/502 GUT and native routes; QC-19 hound native A/B verified. Exact licensed asset staged for import in QA only, no main runtime change.

- 2026-12-10 — QC-19: hound audition QA dependency preflight repair; staged Knight-only armor cue spacing from verified Q04d evidence, NOT RUN. No live audio change.

- 2026-12-10 — QC-19: rebase hound audio audition on live recovery/arrow; launch native paired Kennels using exact retained source WAV. No new runtime asset or sound in main.

- 2026-12-10 — QC-16/QC-19: promote native-verified Knight/Mage late HIT recovery and Ranger primary recipient anchor; exact mechanics/audio, preserve previous VFX; hound CC0 source audition obtained, not imported.

- 2026-12-10 — QC-19: separate hound audio profile and CC0 source audition candidate, no asset import or production audio changes. Main smoke docs-only; runtime integration still pending.

- 2026-12-10 — QC-19: rebase isolated Ranger contact anchor onto live Mage/C3 and launch single native pair; Knight recovery partial evidence, remaining gates pending.

- 2026-12-10 — QC-19: activate paired-native-verified primary Mage crystal fracture (local visual only); 12891 exact original rows and exact PCM; stage isolated Ranger contact anchoring, NOT RUN.

- 2026-12-10 — QC-16: activate native-verified guarded C3 hero stop settle; 20 changed display samples, exact gameplay and audio. QC-19: isolated Mage contact VFX candidate, native QA pending.

- 2026-12-10 — QC-17: Captains Yard LIVE gate verified; exact gameplay and PCM payload; close current scoped arena technical gates. QC-16: launch isolated Knight/Mage late HIT A/B; results pending.

- 2026-12-10 — QC-16: isolated Knight/Mage late HIT visual recovery candidate 9ed8795 from native evidence; runtime NOT RUN, main behavior unchanged.

- 2026-12-10 — QC-16: launch focused D404 and native hero-stop paired gate 48607622881; no main hero changes. Captains Yard production gate 48607482294 running.

- 2026-12-10 — QC-17: verify Night Collectors LIVE; recover Captains Yard actual A/B evidence, enable exact scoped cloth shader and require ffprobe preflight. Original A/B CI red (tool missing); LIVE pending.

- 2026-12-10 — QC-16: isolated opt-in C3 hero stop presentation candidate 5415c41, focused test/recorder staged; runtime not run, main gameplay unchanged.

- 2026-12-10 — QC-17: restore main update, activate native-verified Night Collectors lighting, rebase isolated Captains Yard cloth QA. LIVE and cloth native gates pending.

- 2026-12-10 — QC-17 recovery branch: Night Collectors A/B verified, activation prepared but not on main; Captains Yard QA candidate preserved separately. Main ref write blocked.

- 2026-12-10 — QC-17: verify Watchtower LIVE against native B; Night Collectors B green, retry control A after runner FFmpeg failure. No main runtime changes.

- 2026-12-10 — QC-17: stage synchronized Night Collectors windows, barn and wet-ground reflections in isolated QA. No main runtime change.

- 2026-12-10 — QC-17: promote verified Watchtower moving rain; independently verify Hay and Water Gate production evidence.

- 2026-12-10 — QC-17: promote verified Water Gate current, production gates green for Water Gate/Mill/Hay; stage Watchtower rain A/B in isolation.

- 2026-12-10 — QC-17: independently confirm production Mill V2 and final isolated wheel V5 pair; add offline ZIP comparator to avoid repeated manual checks. No runtime change.

- 2026-12-10 — QC-17: stage Water Gate source-local current in an isolated A/B branch; Mill production V2 native green, Hay main gate pending. No new main runtime change.

- 2026-12-10 — QC-17: activate independently verified V2 water and flame/smoke on the two exact Act II arenas; retain original static wheel and isolated V4/V5. Native main gate pending.

- 2026-12-10 — QC-17: verify native V5 C against prior V4 B; prepare final bounded wheel review, preserve original runtime and stop micro-iterations pending art decision.

- 2026-12-10 — QC-17: V4 wheel atlas and native A/B verified exactly; stage synchronized V5 droplets and splash for isolated comparison. No main runtime change.

- 2026-12-10 — QC-17: V3 offline runner missing FFmpeg; supersede with complete projected V4 wheel, validated local 125-cell atlas, isolated native A/B staged. Main runtime unchanged.

- 2026-12-10 — QC-17: verify exact mill source-layer extraction and stage offline V3 rigid spoke/blade geometry loop; backing draft still unapproved, no runtime changes.

- 2026-12-10 — QC-17: independently verify Hay V2 and wheel B/C paired native evidence; reject wheel B/C visually, begin source-layer separation in isolated QA. No production runtime change.

- 2026-12-10 — QC-17: Hay V2 retry and wheel-face A/B native jobs green; stage source-textured wheel-paddle C and B/C native recording. Perceptual and paired evidence review remain; no production runtime change.

- 2026-12-10 — QC-17: Mill V2 paired evidence verified; Hay control infrastructure retry; stage opt-in projected rotating wheel-spoke pilot. No production runtime change.

- 2026-12-10 — QC-17: owner did not notice V1 arena motion; stage more visible source-local flame/smoke/water V2, native comparison pending. No production runtime change.

- 2026-12-10 — QC-08: display actual HP lost on lethal hits, retain full impact and rules; two focused tests added, 12/12 candidate pass. Reference Gap Closure candidate queue complete; integrated regression and player acceptance remain. [Final report](docs/qa/REFERENCE_GAP_CLOSURE_FINAL.md).

- 2026-12-10 — QC-17: enable independently verified Burning Hay and Mill Channel local environment motion; unchanged gameplay and PCM. Final damage caption gate pending. [Checkpoint](docs/qa/REFERENCE_GAP_CLOSURE_HANDOFF.md).

- 2026-12-10 — QC-08: stage actual HP-loss combat captions; focused unit gate pending; QC-17 both native arena runs identified. Final bounded queue, no production change. [Checkpoint](docs/qa/REFERENCE_GAP_CLOSURE_HANDOFF.md).

- 2026-12-10 — QC-17: stage local Mill Channel waterfall/reflections on exact approved source; Burning Hay and Mill native A/B pending, no production runtime change. [Checkpoint](docs/qa/REFERENCE_GAP_CLOSURE_HANDOFF.md).

- 2026-12-10 — QC-15: enable verified canonical relic names and descriptions in dossier; QC-17 stage local Burning Hay flame/smoke motion candidate. [Checkpoint](docs/qa/REFERENCE_GAP_CLOSURE_HANDOFF.md).

- 2026-12-10 — QC-14: enable verified moving road medic heal link and recipient ring; no combat or audio changes. [Checkpoint](docs/qa/REFERENCE_GAP_CLOSURE_HANDOFF.md).

- 2026-12-10 — QC-14: enable verified scout countdown; QC-15 stage named relic medallions and full dossier tooltips, retain all approved art. [Checkpoint](docs/qa/REFERENCE_GAP_CLOSURE_HANDOFF.md).

- 2026-12-10 — QC-14: fix isolated scout QA parse and attach countdown to objective actor; stage road medic moving heal effect, native checks pending, no production change. [Checkpoint](docs/qa/REFERENCE_GAP_CLOSURE_HANDOFF.md).

- 2026-12-10 — QC-02: enable native-verified Travel transitions and contact cue requests for mill/fisher; stage QC-14 actual scout intercept objective countdown. [Checkpoint](docs/qa/REFERENCE_GAP_CLOSURE_HANDOFF.md).

- 2026-12-10 — QC-02: fix typed frame name in isolated Travel native QA after parse failure; replacement run pending, no production change. [Checkpoint](docs/qa/REFERENCE_GAP_CLOSURE_HANDOFF.md).

- 2026-12-10 — QC-03/QC-14: enable native-verified Fate cloth/header repair and road support cues; stage QC-02 Travel fades and contact audio candidate. [Checkpoint](docs/qa/REFERENCE_GAP_CLOSURE_HANDOFF.md).

- 2026-12-10 — QC-14/QC-18: stage actual trap arming/snared duration and banner recipient visual cues; production unchanged pending native A/B. [Checkpoint](docs/qa/REFERENCE_GAP_CLOSURE_HANDOFF.md).

- 2026-12-10 — QC-03: stage source-locked original cloth/header repair for Fate Spread; production unchanged pending paired native visual review. [Checkpoint](docs/qa/REFERENCE_GAP_CLOSURE_HANDOFF.md).

- 2026-12-10 — QC-18 laboratory source-specific spill/telegraph and QC-05 readable Fate history promoted after native checks; all nine existing skill illustrations reviewed and retained. [Checkpoint](docs/qa/REFERENCE_GAP_CLOSURE_HANDOFF.md).

- 2026-12-10 — QC-05: stage adaptive Fate history panel, larger text and full wrapped consequences; production unchanged pending native capture. [Checkpoint](docs/qa/REFERENCE_GAP_CLOSURE_HANDOFF.md).

- 2026-12-10 — QC-18: stage source-specific laboratory warning and death-spill VFX candidate, production unchanged pending native A/B. [Checkpoint](docs/qa/REFERENCE_GAP_CLOSURE_HANDOFF.md).

- 2026-12-10 — QC-16: enable temporary depth-aware Jack silhouette contour after paired native Last Bell evidence; no gameplay or art changes. [Evidence](docs/qa/REFERENCE_GAP_CLOSURE_HANDOFF.md).

- 2026-12-10 — QC-08: enable verified Mill B4 stable health readouts in the actual Act II encounter, both native packed/spread fights mechanically identical. [Evidence](docs/qa/REFERENCE_GAP_CLOSURE_HANDOFF.md).

- 2026-12-10 — QC-08 Mill packed B4 improves caption separation; spread pending. QC-16 temporary Jack silhouette cue staged, no new main runtime change. [Evidence/checkpoint](docs/qa/REFERENCE_GAP_CLOSURE_HANDOFF.md).

- 2026-12-10 — QC-08: Mill B4 safe lane retention candidate staged in QA branch using existing A/B native runner; production Mill unchanged pending bounded motion comparison. [Checkpoint](docs/qa/REFERENCE_GAP_CLOSURE_HANDOFF.md).

- 2026-12-10 — QC-08: enable owner-aware cached Armory preparation captions after native A/B and idle stability evidence; no art, combat rules or live HUD lane changes. Next Mill. [Evidence](docs/qa/REFERENCE_GAP_CLOSURE_HANDOFF.md).

- 2026-12-10 — QC-08 Armory: verified eight native A/B frames and archived result in [active checkpoint](docs/qa/REFERENCE_GAP_CLOSURE_HANDOFF.md). Opt-in exact-input cache candidate and stability probe on QA branch; no production runtime, art, combat rules, release or owner-approval change.

**ACTIVE CONTINUATION — Reference Gap Closure 7.0 (owner priority, 2026-12-10):** Read [the current checkpoint](qa/REFERENCE_GAP_CLOSURE_HANDOFF.md) and [21-criterion ledger](qa/REFERENCE_GAP_CLOSURE_7_0.md) before following any historical next-step notes. Q08 packaging/publication is explicitly paused. Do not restart the 412-reference research or the completed Q01–Q07 scoped checks. Next: inspect Armory candidate fdb60faf95561b152ac5780f7066675ba075d38d and native run 48542354652; update checkpoint after each logical step.

**Reference Gap Closure 7.0 — owner-directed priority reset (2026-12-10):** [21-criterion crosswalk](qa/REFERENCE_GAP_CLOSURE_7_0.md) against original R2 registry (412 DF; 207 visually verified; 205 H after repeat). Q01 scoped accepted; QC-01–20 remain partial/open as detailed, QC-21 release work deferred by owner. Current main selected smoke 48538899430 SUCCESS GUT 492/492 with shutdown diagnostics remaining; no human acceptance. Q08 isolated diagnostic workflows 48539329168 / 48540166069 succeeded but NO further build work/promotion/publication. First actual candidate Armory joined HP/name owner-aware preparation `fdb60faf95561b152ac5780f7066675ba075d38d` on qa/reference-gap-armory-caption native A/B 48542354652 in_progress. Default false, no art/mechanics changes; verify exact four native pairs and all actor ownership before promotion. Next Jack/Homunculus, Mill stable captions, Fate source-locked repair, remaining character/Travel quality. Do not restart research or count technical checks as aesthetic closure.

**Q07d native evidence / promotion (2026-12-10):** [48535967816](https://github.com/zampolit73/Misdeal/actions/runs/48535967816) SUCCESS on `ca88531e21f34fd66565ab3bd1f2c4591cde1c61`: 229/229 bounded checks, 4 actual 1280×720 frames reviewed (cart locked/unlocked, wager result +6 gold/debt +9, linked ending), artifact 16400149781 SHA256 `1645ba7735b085f14a8e61e6ce181d01c2a5ccb4f4f6002b5d37596a80bb3756`, ZIP CRC and all six evidence hashes independently verified. Promote exactly tested catalogue blob `2a76b1d5ac2659e5cc6b03316a85831201334c81` and run model blob `63f22f9e46958863a7f2f65a11eb33646f39e4c9`; both main preimages equal branch fork 7733393. 29/63 choice result descriptions, 45 cards retained, no game-rule/art/schema change. Controlled boss, not natural full run. Existing full selected regression remains 492/492 at 0982b32; current main regression pending. Q07e bounded atmosphere review still open; preserve accepted art and 72 historical Travel routes. Next Q08 current internal package and rights evidence; strict release remains NO GO (10 errors), no public distribution or export preset yet. No inferred owner acceptance.

**Q07d retry / Q08 current rights preflight (2026-12-10):** Q07d [48535077950](https://github.com/zampolit73/Misdeal/actions/runs/48535077950) imported successfully but native fixture failed at parse (dynamic cart result assigned with := could not infer type); no native frames or behavior verdict. Corrected test-only String annotation on [ca88531](https://github.com/zampolit73/Misdeal/commit/ca88531e21f34fd66565ab3bd1f2c4591cde1c61); exact production candidate unchanged; retry [48535967816](https://github.com/zampolit73/Misdeal/actions/runs/48535967816) queued at checkpoint. Do not promote before native evidence. Q08 preparatory [rights check 48535857130](https://github.com/zampolit73/Misdeal/actions/runs/48535857130) on [9f33bb0](https://github.com/zampolit73/Misdeal/commit/9f33bb0aff3c651b07e811deef342e34ecb6bf2d) reused unchanged existing checker with complete Git history, no new assets or status changes. Actual logs: DEV 861 changed / 861 registered, 8 warnings, 0 errors, exit 0; RELEASE 10 errors, exit 1: 7 legacy groups unresolved, audit incomplete and 2 missing release evidence fields. 133 batches, no active export preset. See [Q08 release gates](qa/QUALITY_COMMERCIAL_READINESS_Q08.md). Historical internal E pack ~877.5MB only, no current Windows export. Public release NO GO. Q07e bounded atmosphere review remains open; preserve previous 72 actual Event→Travel→Table routes and source art, no blanket repaint. Main smoke 48535216204 was docs-only, not a new runtime regression. Next verify Q07d retry, finish Q07e using existing evidence, then current internal pack and actual Windows template/rights/package review. No release gate bypass, no deployment.

**Q07d event-link copy staged (2026-12-10):** [candidate dbd2998](https://github.com/zampolit73/Misdeal/commit/dbd29986580148f2bd038eb6a1a58a6d93d67557), branch qa/quality-q07-event-links, [native run 48535077950](https://github.com/zampolit73/Misdeal/actions/runs/48535077950) in progress. Add 29 optional result_copy annotations to existing 63 event options; independently parsed catalogue comparison confirms all 45 cards and every other field identical after stripping only these annotations. Resolve actual completed actions instead of infinitive labels; show exact new road debt and purchased relic title. Witness is not documentary proof; wheel/transport, iron, guide, toll records, crew, and ending logic unchanged. No new art, save fields or gameplay effects. Bounded runner checks all annotated choices, exact gold/debt, flags and history, no double resolution; actual locked/unlocked cart choices, wager summary and ending based on earned wheel/transport/ledger facts (controlled boss, not natural campaign). No promotion yet. Previous main smoke 48533683643 cancelled during GUT when Q07c was promoted, not a pass/failure. Most recent complete selected regression remains 492/492 at 0982b32. Q07c main 7733393 verified separately 92/92. Next inspect Q07d artifact and promote exact tested production blobs only if green. Then Q07e bounded atmosphere/narrative review and Q08 commercial readiness; do not repeat broad audits or close unresolved release/manual gates.

**Q07c Wizard voice promoted (2026-12-10):** [48533905672](https://github.com/zampolit73/Misdeal/actions/runs/48533905672) at c5707be237bae9ccff9582d4bc6bca747b5cae0e SUCCESS 92/92, artifact 16401170831 SHA256 5f08d4758d3f57b6fa7ae02f5f339e7e4bbce20a7158bdc44b27b23abd51fc58, ZIP CRC and all seven manifest hashes independently checked. Five actual 1280x720 screenshots reviewed, four chapter lines fit at 14/13/13/13px, ordinary result at 16px; speaker distinguishes ВОЛШЕБНИК vs ИТОГ, previous outcome remains in tooltip/history at chapter transition. All 13 slots tested via existing dealer and controlled outcomes, no natural combat claim. Promote exact tested host blob e02b0a0d387c7fcac8f8cbfc7bd6f3c3b9045f97 only; all art, rules and state unchanged. Main 48533683643 was still running at checkpoint, no new full-regression claim. Q07d next: specific actual event outcome copy for existing linked facts, including exact debt and acquired relic, distinguish unlocked prerequisites from costs. Avoid inventing new consequences.

**Q07a/b promoted (2026-12-10):** [48519796300](https://github.com/zampolit73/Misdeal/actions/runs/48519796300) at 10a3c82ac1b6e41c485a78c7a92ca7739bdd9e7d SUCCESS, 127/127 bounded native checks, artifact 16391855387 SHA256 abf15fe8a1655c4e79ab5664c2b81e2c06f85e349b23b07bdf19beaf90aab325, ZIP CRC and all ten evidence hashes independently verified. Eight 1280x720 actual frames reviewed: next offer and Fate journal for success/miss, all four final fact combinations. New text preserves eight flags, reward, outcome IDs, RNG and history; divide only available with both existing prerequisites, actual enabled choice commits; city still available with missing facts. Controlled battle/boss outcomes, not natural complete campaign. Exact two runtime blobs promoted; standalone expanded road smoke retained on branch pending independent execution (no false pass). Existing selected regression 492/492 at 0982b32 remains prior result; main recheck needed. No art, stats, save schema or new ending. Next Q07c: Wizard's voice at four chapter boundaries; preserve narrative facts and ordinary outcome lines. Remaining Q03/Q04/Fate/manual and release gates unchanged.

**Q07a/b narrative and epilogue candidate; main regression verified (2026-12-10):** [main smoke 48516819979](https://github.com/zampolit73/Misdeal/actions/runs/48516819979) SUCCESS at `0982b32d2c2dc7d03e568d84c3dda367a25e551a`, Godot 4.7.2 import, campaign planning 22 encounters, real GUT 492/492, selected native smokes, approved hero Battle→Reward→Table, D413 dossier and Batch03 72/72 actual Event→Travel→Table routes (360 frames logged). This is selected CI coverage, not human release acceptance; Batch03 exit 305 ObjectDB instances leaked, unresolved (not attributed to production). Q05 focus/clean fixture correction verified. [Q07 candidate 10a3c82](https://github.com/zampolit73/Misdeal/commit/10a3c82ac1b6e41c485a78c7a92ca7739bdd9e7d) on qa/quality-q07-road-consequences: eight existing battle flags receive concrete consequence copy, four missed timed goals receive truthful negative messages; existing third ending now explicitly shows current ledger/transport status beneath its button rather than tooltip-only requirements. Same facts, reward, choice, ending IDs, art and save schema; no runtime promotion. [Native Q07 48519796300](https://github.com/zampolit73/Misdeal/actions/runs/48519796300) in progress at checkpoint: eight planned actual PNGs (success/miss offers and Fate journal, all four ending prerequisite combinations), real resolution model with controlled outcomes and independent expected copy, rewards/facts/RNG/history. Existing Q07a expanded road smoke remains authored, not executed. Next inspect native artifact, correct only concrete issues, transfer exact tested runtime blobs on success; then Wizard character voice and Act I/II narrative continuity. Q03/Q04/D381, manual art acceptance and release gates remain open.

**Q06d relic view verified / Q07a staged (2026-12-10):** [48516116448](https://github.com/zampolit73/Misdeal/actions/runs/48516116448) at bb4148c9dd0cc3dccb4940401029af78ce852242 SUCCESS. Save GUT 12/12 (earlier isolated run 48515178302 7/12 because clean checkout lacked res://.tmp; test setup now creates its own directory and actual New Game selection precedes pressed). Promote exact tested test-only blob 22ae10c2925fa9a537db58b3347d744773078e45, no menu logic change. Main smoke 48512808965 previously 491/492; 48515045796 failed during GUT before fixture fix, full rerun required. Artifact 16391245621 SHA256 f2e3498baa1f374105864365ea53242619dd0a2195cbc9dec8065d8d72dff906, ZIP CRC + all six listed hashes verified. Three native 1280x720 frames reviewed: both reliquary pages 25/25 found (13+12 objects), merchant three distinct canonical relics. Preserve accepted Relic Art V2; no proven redraw requirement. Only two selected detail descriptions and one merchant stock captured, not all per-item text, locked niches or purchase action. Q06 bounded main pass complete; manual art approval/remaining Q03/Q04 issues, event actor review beyond Gart and full regression stay open. Next Q07a: candidate [bb21772](https://github.com/zampolit73/Misdeal/commit/bb217722c51096caa60e2ace42fd14e109a069b7) on qa/quality-q07-road-consequences, eight specific successful battle consequences and four missed timed objective descriptions in existing journal/offer summaries. No rewards, flags, RNG, save shape, art or rules changed. Candidate not executed; verify affected existing smoke and native copy before promotion. Then epilogue clarity and story payoff.

**Q06c role readability promoted (2026-12-10):** [48513080310](https://github.com/zampolit73/Misdeal/actions/runs/48513080310) at `0d729067c54fc9fe958fb2886d8bfa4b7f3fa475` SUCCESS. Artifact 16387751602 SHA256 3185a9bd1fae14999fa47ab6808d411038b49909b8a31a180ede18c4432d16f7, ZIP CRC and 11 manifest hashes independently verified. Nine actual 1280x720 frames reviewed: three archive descriptions fit 66/108 px, controlled medic heal 18 HP and snare one hero, natural banner buff one ally. Exact bestiary copy blob 3025716f782b5a9ec03f01adbce1587babebec5f promoted, main preimage equal candidate base. No art/stats/mechanics changed; four ObjectDB instances leaked at capture exit, unresolved. Main full GUT [48512808965](https://github.com/zampolit73/Misdeal/actions/runs/48512808965) 491/492 (93 scripts, 105359/105360 assertions): sole failed test test_run_save.gd::test_cancel_new_game_confirmation_changes_nothing line 156 expects Start focus after direct handler invocation while actual initial focus is Continue. Q05b intentionally changed default focus and dialog restores previous focus. Update fixture to focus Start before emitting actual button, assert Continue initial focus and unchanged save bytes. No production focus rollback. Next Q06d native reliquary pages and camp merchant; preserve 25 accepted relics and art, make evidence-driven changes only.

**Q06a promoted — Southern Road bestiary (2026-12-10):** [48512002062](https://github.com/zampolit73/Misdeal/actions/runs/48512002062) at `743c3ca4fc51beda77894482146405d1da06faf5`: native capture PASS, GUT 14/14, production Act II start 62/62; actual shield/crossbow copied resources recorded exact independent encounter IDs and persisted on reopening. Artifact 16387071735 SHA256 6b6e230fa2b665b4c559409006ebee0da6fdf838ac50a140085f691675614ce6, ZIP CRC and all eight manifest hashes verified; all four RGB screenshots pixel-identical to previous reviewed native artifact. Promote exact four runtime and two GUT blobs only, all six main preimages equal candidate base 1bac399. No new art/stats/achievement schema or retrospective discoveries; Q05 full regression still open. Live start fixture used controlled completed Act I save, no full run or Wave II acceptance. Exit warning 42 ObjectDB instances leaked in live QA teardown; not resolved or attributed to production. Q06c next: actual support role readability (medic/trapper/banner), then Q06d relics. Preserve approved portraits and sprites.

**Q06a real encounter identity fix / Q06c source art review (2026-12-10):** [48510980972](https://github.com/zampolit73/Misdeal/actions/runs/48510980972) native bestiary succeeded, focused GUT 13/13; real Act II combat-start gate 55/59, four failed because duplicated tier-scaled UnitData loses resource_path. Artifact 16386322486 SHA256 55014737778d8d517dbe8b55c04b7cf270d78bb909e9e9ab9634bf5c4f6b5b07, ZIP CRC and six evidence hashes independently verified; four actual 1280x720 frames reviewed, all 11 human portraits loaded, locked names/art hidden, old Act I collection unchanged. Candidate [`743c3ca4fc51beda77894482146405d1da06faf5`](https://github.com/zampolit73/Misdeal/commit/743c3ca4fc51beda77894482146405d1da06faf5) in qa/quality-q06-bestiary preserves exact source ID metadata before duplication, archive reads authored path first and only whitelisted Act II metadata when pathless. No role guessing, stat or mechanic changes. Independent expected encounter paths, actual copied actor and reload checks added; new focused GUT identity case. [48512002062](https://github.com/zampolit73/Misdeal/actions/runs/48512002062) running at checkpoint, no production promotion. Q06c: all 11 current human atlas images and Gart mill/XIII art reviewed. Gart identity coherent; retain approved art. Prioritize field medic role readability (hood and cudgel do not strongly communicate healing), scout/trapper differentiation and banner visibility in actual 1x combat. Colored streaks shown in tool preview of two old atlases need alpha-decoded verification, not proven runtime corruption; don't repaint based on viewer artifacts. No source-art changes. Next inspect live gate, then Q06c targeted native role comparison/approved visual candidates if needed; Q06d relic surfaces. Q05 full regression remains incomplete.

**Q06a retry / Q06b hero identity review (2026-12-10):** Q06a run [48509787506](https://github.com/zampolit73/Misdeal/actions/runs/48509787506) failed in native QA startup (SceneTree preloads of archive/scene caused RunState/SoundDirector compile failures before autoload registration, then timeout; no PNGs). Retry 48510859698 was rejected for malformed workflow YAML from replacement of a regex end marker; no job ran. Both QA-only defects corrected; runtime candidate blobs unchanged. Current branch `qa/quality-q06-bestiary` [`2138cf3a8542ea90f9f5bb59efc0800d9e62cd04`](https://github.com/zampolit73/Misdeal/commit/2138cf3a8542ea90f9f5bb59efc0800d9e62cd04), [48510980972](https://github.com/zampolit73/Misdeal/actions/runs/48510980972) importing/capturing at checkpoint. Added affected GUT suites and actual Act II campaign entry/combat-start discovery/reload gate; no fake victory, prior Act I victory is a controlled fixture. Q05 main smoke 48508745209 cancelled during GUT, not a full regression pass. Q06b: reviewed existing exact D412 3×25 source atlases, D413 portraits and real historical development/dossier/motion evidence; roles recognizable in six sampled frames of Mill/Kennels. Mage hooded development art vs bareheaded D412/D413 and strong violet glow are a cross-surface art-direction note, not proven gameplay defect. Preserve approved art, no global scale/repaint; if revising approved Mage art, D168 options and acceptance required. See [Q06 details](docs/qa/QUALITY_CHARACTER_RELIC_Q06.md). No Q06 production promotion. Next inspect 48510980972 results, transfer confirmed runtime only; Q06c Gart and Act II enemy/event identity and Q06d relic display, reuse evidence where unchanged. Q03/Q04/D381 separate gates retained.

**Q06a candidate — Southern Road bestiary (2026-12-10):** [Q06 evidence and priorities](docs/qa/QUALITY_CHARACTER_RELIC_Q06.md). Confirmed missing Act II archive registrations (11 existing human roles) and missing roster entries. Candidate [`bf8e4b8a`](https://github.com/zampolit73/Misdeal/commit/bf8e4b8ae7583baa6a4c1266112d8103f104cd1d) on `qa/quality-q06-bestiary`, [native run 48509787506](https://github.com/zampolit73/Misdeal/actions/runs/48509787506) in progress at checkpoint. Reuses existing combat portraits, keeps unknown entries hidden, preserves 26-entry legacy achievement denominator and does not grant retrospective encounters. No new artwork, balance or Fate changes. No Q06 runtime promotion yet. Next: review native captures and run affected GUT tests plus live Act II encounter registration gate; then promote confirmed changes only. Q05 main smoke [48508745209](https://github.com/zampolit73/Misdeal/actions/runs/48508745209) in progress at checkpoint. Preserve D412/D420 and Relic Art V2; Q06b hero identity and gameplay-scale review, Q06c enemy/event actors, Q06d actual relic screens. Q07/Q08 follow.

**Q05j native reward copy accepted; Q06 next (2026-12-10):** [native run 48506018792](https://github.com/zampolit73/Misdeal/actions/runs/48506018792) succeeded at `6a6861f47c079ea7616cb26411fe9bd8faf4c959` (Godot 4.7.2, production Reward scenes in isolated synthetic post-combat fixtures, not GUT or a full campaign). Artifact 16385415516 SHA256 `6c316a95b3efaf1bddce8bdc1b34cb9da9d6b59e4e559f83f00e81c2c0179dc1`, ZIP CRC and six manifest hashes independently verified; four native 1280x720 frames reviewed, 43 visible label rows, no clipped lines or failed assertions. Previous Q05i artifact independently verified; RGB changes: loot/wager 0 pixels, debt 11844 (354,42,926,137), elite 3260 (436,450,928,489). Only two exact tested runtime blobs transferred from candidate (blind_quiver Resource description and Reward prospective debt text); main's previous blobs match the candidate base. No art, reward amounts, modifiers or claim logic changed. Debt remains until actual claim; interval multiplier remains 0.78. Godot exit warning: two ObjectDB instances leaked; not investigated or claimed fixed. Bounded Q05 implementation pass complete, full main regression/manual acceptance still open; D381 Fate clean plate separate and unchanged. Next Q06 Character & Relic Quality, preserve approved hero C3 and relic V2 C, inspect actual asset mapping and gameplay-scale evidence before artwork proposals. Q03/Q04 unresolved gates retained.

**Q05k representative event review verified (2026-12-10):** [evidence](docs/qa/QUALITY_INTERFACE_MENU_Q05.md). [48505633998](https://github.com/zampolit73/Misdeal/actions/runs/48505633998) green at 71700008b892e790e09d173285612b70188c8e16, artifact 16383611468 SHA256 2a6f1ff26fec735b2e3a5ab47e7f6b2a3c84c954fefd51d4857f22ed54c480f4; independent ZIP CRC and six manifest hashes verified. Reviewed all four actual 1280x720 screenshots: borrowed_boots, whispering_well, act2_southern_ruts, act2_grain_ledger. 102 visible Label rows (29/27/20/26), no reported clipped lines, 11 visible choices (3/3/2/3), first enabled focused in each, paid choices unavailable with zero gold as expected, no outcomes applied. Preserve shared event card style and approved illustrations. Minor casing/price-sign differences across acts not worth global rewrite; Well old low-resolution artwork is retained rather than unapproved redraw. Representative synthetic scenes only, no comprehensive late-state or physical-input certification. Q05j [48506018792](https://github.com/zampolit73/Misdeal/actions/runs/48506018792) still importing when checked, no candidate promotion. Q05 remaining: verify reward copy candidate then consolidate UI pass; Fate locked clean-plate restoration separate, full main regression and manual acceptance still open. Next Q06 characters/relics quality, avoid redundant broad tests. No runtime changes in this session.

**Q05i reward review verified / Q05j copy polish / Q05k events staged (2026-12-10):** [evidence](docs/qa/QUALITY_INTERFACE_MENU_Q05.md). [48504698755](https://github.com/zampolit73/Misdeal/actions/runs/48504698755) green at 291625834f0c5f0f39c5f79973a8d569dc0f9d05, artifact 16384165507 SHA256 bf7333b166e0bb47899833938ac1d3ca12e10ca3c2e34e935588146aed8c8294, ZIP CRC and six evidence hashes independently verified. Native four 1280x720 reward screenshots reviewed as montage: ordinary/debt loot 25/50 gold, Crypt Guard options dead_mans_shield/blind_quiver/cracked_focus, death wager gold/artifact:vanguard_spurs/bonus_upgrade with debt. All 43 visible Label rows have no clipped lines; no reward granted, no debt consumed, no save path. Preserve approved reward art and layout. Reviewed description/interval fields of 25 registered artifact Resources: blind_quiver has same interval/frequency ambiguity (0.78 multiplier). Also debt title incorrectly says already cleared before claim; actual RunState.apply_reward clears it at claim. [Q05j branch](https://github.com/zampolit73/Misdeal/tree/qa/quality-q05-loot) `6a6861f47c079ea7616cb26411fe9bd8faf4c959`, [native run 48506018792](https://github.com/zampolit73/Misdeal/actions/runs/48506018792) in progress: only quiver description and prospective double-loot title/summary changed, no mechanic/asset change, QA asserts exact modifier/copy/debt not yet cleared and no clipped labels. Candidate not promoted. [Q05k events branch](https://github.com/zampolit73/Misdeal/tree/qa/quality-q05-events) `71700008b892e790e09d173285612b70188c8e16`, [native run 48505633998](https://github.com/zampolit73/Misdeal/actions/runs/48505633998) in progress: actual Act I Borrowed Boots and Well at zero gold, shared Act II deck opening zero gold and Grain Ledger 100 gold, representative isolated scenes, no outcome applied, 4 screenshots and label/button geometry; no full event rerun or runtime change. Main smoke 48504815073 green docs-only (Godot/GUT skipped), runtime c16a539 smoke 48504560018 cancelled; full regression still unconfirmed. Next review Q05j/Q05k native frames, compare exact IDs and geometry, integrate verified copy if good, select bounded event polish only where proven. Q03/Q04/Fate unresolved issues retained.

**Q05h promoted / Q05i reward surfaces staged (2026-12-10):** [evidence](docs/qa/QUALITY_INTERFACE_MENU_Q05.md). [48502292964](https://github.com/zampolit73/Misdeal/actions/runs/48502292964) green, archive SHA256 dd98b96780d96cd50d33f24cc1a701dcbb2a2e9cd2dad0b611951038d5d1df5a and six evidence hashes verified. Exact 12 offer IDs/roles/titles, 86 Label rows no clipped lines, non-effect rows identical, RGB changes limited to effect text (Knight 5653, Ranger 4717, Mage 3570, trio 5065 pixels). Four native views reviewed (full Ranger, four-screen montage); interval signs/colors match Resources. Exact six description-only Resources and two presentation script blobs promoted atomically at [c16a539](https://github.com/zampolit73/Misdeal/commit/c16a539a40bce8bed7c8aaacc2d161b41a862553), no QA script or gameplay changes. [Q05i branch](https://github.com/zampolit73/Misdeal/tree/qa/quality-q05-loot) `291625834f0c5f0f39c5f79973a8d569dc0f9d05`, [native run 48504698755](https://github.com/zampolit73/Misdeal/actions/runs/48504698755) queued: actual Reward._ready for four isolated post-combat fixtures (25 gold, 50 debt gold, Crypt Guard relic selection, death wager with debt), real option IDs and eligible artifact checks, gold/artifacts/upgrades/debt unchanged, no player slot, four screenshots and visible Label geometry. No loot runtime change or result claimed. Next inspect native reward screens, address demonstrated defects, then event choices in both acts. Full main regression not yet confirmed; Q03/Q04 and Fate source lock issues remain.

**Q05g verified / Q05h precise development copy (2026-12-10):** [evidence](docs/qa/QUALITY_INTERFACE_MENU_Q05.md). [48500996203](https://github.com/zampolit73/Misdeal/actions/runs/48500996203) green, ZIP/six hashes verified, actual four native screens reviewed, 12 offers covering all nine upgrades, 86 Label rows/no reported clipped lines. Keep approved art/layout. Found semantic mismatch: attack_interval_multiplier changes interval, not frequency; .62 means nominal +61.29% frequency before floor/other modifiers, not +38%. [Q05h branch](https://github.com/zampolit73/Misdeal/tree/qa/quality-q05-development) `a1c23e933c66ac5e883ec8f7fa5c794ba3741924`, [native run 48502292964](https://github.com/zampolit73/Misdeal/actions/runs/48502292964) pending. Six Resource descriptions changed only (non-description lines exact), quick/compact reward copy and development effect color correct longer interval red/shorter green; area damage term and primary damage clarified. Same values, art, mechanics, layout. Candidate gate matches interval text/color to actual Resources and checks unclipped labels, same four profiles. No promotion yet. Smoke 48500647363 cancelled, full main regression not confirmed. Next verify Q05h native output and exact offers, consider promotion, then relic/loot and Act I/II events. Prior Q03/Q04 and Fate issues retained.

**Q05f promoted / Q05g development review staged (2026-12-10):** [evidence](docs/qa/QUALITY_INTERFACE_MENU_Q05.md). [Dossier 48499985622](https://github.com/zampolit73/Misdeal/actions/runs/48499985622) green; ZIP/six hashes verified; four observation dictionaries exact, all 53 squad labels unchanged; pixel comparison table/Fate/reader identical, squad only 834 differing pixels; native B reviewed, legacy chrome removed. Exact tested Codex blob `44668dd18499dc0ecb9cb148a965eb79139d59c4` promoted at [c855352](https://github.com/zampolit73/Misdeal/commit/c855352fd520f6e6186aeaa93bac52cd96fff611). Main smoke 48499692884 cancelled during import, new [48500647363](https://github.com/zampolit73/Misdeal/actions/runs/48500647363) pending at check; manual F5 not done. D381 and DESIGN_SYSTEM lock Fate composition; approved exact runtime/master and three edge masters located, no clean plate in inspected directories. Preserve masks and defer separately reviewed clean-plate repair (no ghost data; I–XIII and Act II). [Q05g branch](https://github.com/zampolit73/Misdeal/tree/qa/quality-q05-development) `c7c4b08c5e06a714c547a880cc7d0b5c4e731493`, [native run 48500996203](https://github.com/zampolit73/Misdeal/actions/runs/48500996203) in progress: actual production HeroDevelopment via Reward._ready for four synthetic first-tier post-combat profiles, all 3 solos and trio, real offered IDs/roles/titles, no reward grant/player slot, four 1280x720 PNGs + text observations. Old CI3 reward fixture manually rewrites legacy cards; not sufficient. No development runtime/art changes yet. Next inspect actual screenshots and select only necessary polish; Q03/Q04 and Fate open issues retained.

**Q05b promoted / Q05c–e reviewed / Q05f dossier correction (2026-12-10):** [native evidence](docs/qa/QUALITY_INTERFACE_MENU_Q05.md). [Menu 48498953814](https://github.com/zampolit73/Misdeal/actions/runs/48498953814) green, ZIP + six hashes verified, four native screenshots reviewed, Continue-first focus/primary, two fully visible status lines, amber error, real Escape cancel/restored focus, unchanged isolated save. Exact tested `scripts/main.gd` blob `ba9e232de2a93e30c429c11e40699b1c9a21e924` promoted at [f1d7a7b](https://github.com/zampolit73/Misdeal/commit/f1d7a7b2393c249b452916ecf3333a5542c2d0af); main regression 48499692884 pending at check, ordinary F5 not manually tested. [Table 48499139055](https://github.com/zampolit73/Misdeal/actions/runs/48499139055) green, ZIP/six hashes verified, four actual frames, same first Ranger offers whispering_well/borrowed_boots and zero resolved; modal closure restores table. Keep approved table and full card reader. Fate visible cleanup masks hide baked sample cards/wrong numeral; need clean plate or verified texture-matched repair, do not simply remove. Dossier legacy high-z corner marks overlap headers/counts. Q05f [branch](https://github.com/zampolit73/Misdeal/tree/qa/quality-q05-table) `3d881841e3a1b24d4ba5d3eb922c615293a276c3`, [native run 48499985622](https://github.com/zampolit73/Misdeal/actions/runs/48499985622) pending: hide five legacy _MisdealChrome layers only after selected Codex book loads, preserve fallback, art, data and controls. Next inspect candidate A/B and unchanged geometry/data; then Fate clean plate strategy and later card/upgrade states. Q03/Q04 unresolved acceptance items remain. No other runtime promotion.

**Q05b test correction / Q05c–e table capture staged (2026-12-10):** [evidence](docs/qa/QUALITY_INTERFACE_MENU_Q05.md). Initial menu run 48498430991 cancelled by newer push; corrected test to inspect actual disabled style rather than normal style; runtime candidate unchanged. [Replacement run 48498953814](https://github.com/zampolit73/Misdeal/actions/runs/48498953814) in progress at `b10aff0cfe07f790e29dbe3dcf199f59cf60e480`. Inspected actual approved table and modal paths. [Table branch](https://github.com/zampolit73/Misdeal/tree/qa/quality-q05-table) `ba34d1a5a2fc3297b924a981ea0a5b61867082a3`, [native run 48499139055](https://github.com/zampolit73/Misdeal/actions/runs/48499139055) started: natural first Ranger two-card deal, Fate Spread, Squad, full card lore reader, four 1280x720 PNGs; real signal entrypoints and modal close, identical offers/zero card resolutions, restore deal, empty isolated save path. Collect label bounds/font/line counts; actual visual review pending, no physical input or native pass claim. No runtime or asset promotion. Next inspect both archives, choose bounded UI changes, preserve approved table composition. Earlier Q03/Q04 issues remain.

**Q05a verified / Q05b focused menu polish (2026-12-10):** [native evidence and candidate](docs/qa/QUALITY_INTERFACE_MENU_Q05.md). Q05a [48497089878](https://github.com/zampolit73/Misdeal/actions/runs/48497089878) green, ZIP and six manifest hashes verified, four actual 1280x720 PNGs reviewed at 1x, correct Continue eligibility/no button intersections/unchanged synthetic fixture. Valid save wrongly emphasizes Start as primary and initial focus; 13px status technical timestamp and subtle corruption text. Retain approved menu art, positions and existing Cancel-first dialogue. Q05b [branch](https://github.com/zampolit73/Misdeal/tree/qa/quality-q05-menu) `26f7ff994e01eafdb731bcd1f01ade730d197797`, [native run 48498430991](https://github.com/zampolit73/Misdeal/actions/runs/48498430991) in progress: valid Continue primary/focus, 15px two-line localized save status, warm warning text; same assets/geometry/validation/routing, QA campaign plate preserved. Candidate test adds exact initial focus/texture/status checks, safe dialog Cancel focus, actual Escape cancellation/restoration and no clipped lines; clean/exclude synthetic fixture and .bak (baseline artifact included synthetic backup, no player data). Main gameplay/UI unchanged. Next inspect B native screenshots and result, consider promotion, then table/choice cards. Prior Q03/Q04 open issues remain.

**Q04d/e technical investigation complete / Q05a menu baseline (2026-12-10):** [evidence](docs/qa/QUALITY_COMBAT_IMPACT_Q04A.md). Q04d [48495043474](https://github.com/zampolit73/Misdeal/actions/runs/48495043474) green, ZIP and 14 manifest hashes verified, exact 526 frame/65 gameplay/56 actor cue rows, 58 same requests, sole disposition change f423 hit_armor throttled→played (8/9→9/9, zero clipping). Added cue changes later voice IDs/pitch RNG, PCM difference extends 7.05–9.37s; no listening approval, no production promotion. Q04e six retained native ledgers: 69 ordinary hero attacks, 76 damage diagnostics all expected contact pose; prep 68/69, lone Knight hit-interrupted. All 29 Knight contact actor/victim AABBs intersect (not pixel contact proof); ranged small estimated anchoring gaps on 3 lethal hound hits do not justify global rewrite. Keep approved choreography. Q04 scoped technical review complete, subjective AV review, ordinary wall-clock coverage, licensed hound audio, Q03 captions and Kennels teardown remain open. Q05a [branch](https://github.com/zampolit73/Misdeal/tree/qa/quality-q05-menu) `966b69d08959a878d4446b4e8a70e092766a4ff6`, [native run 48497089878](https://github.com/zampolit73/Misdeal/actions/runs/48497089878) queued: current actual approved main menu empty/valid isolated Ranger checkpoint/corrupt save/new game confirmation (no destructive confirmation), four 1280x720 PNGs, focus/disabled/status geometry and unchanged fixture bytes. No runtime/art changes. Next review actual screenshots and select bounded UI improvement.

**Q04b/c verified / Q04d armour audio pilot (2026-12-10):** [evidence and scope](docs/qa/QUALITY_COMBAT_IMPACT_Q04A.md). [Q04b 48494040833](https://github.com/zampolit73/Misdeal/actions/runs/48494040833) 3/3 green, three ZIP digests and 21 file hashes verified, 1,679 sampled frames/153 exact prior gameplay events, 132 mixer requests (118 played, 14 throttled, 0 missing/unknown/no-voice), 30.033s actual stereo PCM, zero clipping. Seven step and five same-tick splash suppressions retained. Distinct Armory hit f423 (8 HP) follows f420 (7.8 HP) by 50ms; both attack and armour impact cues suppressed. Three hound attacks use skeleton-swing through technical bone_thrall role; animal-specific replacement needs suitable approved licensed audio. Q04c: all 16 sampled enemy deaths reach all six authored poses, fade after +36 ticks; no skipped terminal pose, uniform fade not a demonstrated defect. No hero death or full-speed perceptual acceptance. Q04d [branch](https://github.com/zampolit73/Misdeal/tree/qa/quality-q04-armor-audio) `f697493a4121cc5ef3f2105a1fd4c888d65775f1`, [paired native run 48495043474](https://github.com/zampolit73/Misdeal/actions/runs/48495043474) pending, supersedes 48495014666 (failure-only AVI glob correction). One real packed Armory A/B: isolated fixed-clock metadata hit_armor spacing 175→50ms, require only f423 impact restored, exact gameplay/frame/cue requests, unchanged PCM duration and no clipping. No production runtime/assets modified; candidate not tested yet. Next inspect result and actual A/B audio, then remaining physicality; do not restart broad suites without evidence. Kennels teardown and Q03 caption acceptance remain open.

**Q04a technical verification complete / Q04b audio baseline staged (2026-12-10):** [evidence](docs/qa/QUALITY_COMBAT_IMPACT_Q04A.md). Q04a [48492846810](https://github.com/zampolit73/Misdeal/actions/runs/48492846810) 2/2 green; two ZIP digests/20 file hashes verified, 526+685 frames and 65+79 ordered events per side, six matched held impacts, 48 changed recoil samples, max extra horizontal displacement 2.247px, exact gameplay/pose/phase/positions/HP, zero new HP intersections or caption shifts. Twelve native contact crops reviewed: difference small at native scale. Keep candidate isolated; no artistic approval or rollout. Q04b [branch](https://github.com/zampolit73/Misdeal/tree/qa/quality-q04-audio-baseline) `37ff2593155480d532236622aa58f9a0e79a7b74`, [native run 48494040833](https://github.com/zampolit73/Misdeal/actions/runs/48494040833) started. Three original packed fights A-only; existing opt-in fixed 60Hz recording clock, actor/mixer cue diagnostics, actual stereo 48kHz PCM and MP4 audio, exact normalized event hashes against Q03b (65/56/32), family-wise played/throttled/no-voice and PCM peak/RMS/clipping. No runtime or asset changes. Next inspect the three archives and audio evidence before any scoped sound candidate. Full-speed perceptual review, Armory caption ownership, Kennels teardown and full campaign gate remain open.

**Q03f closed as experiment / Q04a started (2026-12-10):** [evidence and scoped impact gate](docs/qa/QUALITY_COMBAT_IMPACT_Q04A.md). B3 native 48489981632 2/2, both archives and 20 hashes independently checked, exact mechanical rows/events; zero intersections/ownership risk but actor-relative HP jumps >=25px B2 34→B3 42 and max 66→93px. Retain live A; B2 archived as promising, no rollout or further caption permutations now. Q03b six silent baseline archives and 30 hashes checked, 3746 frames/336 ordered events, 99 ordinary attacks/106 diagnostic damage rows, 90/99 with sampled prep in preceding 12 ticks. Six hits without sampled HIT/DEATH within 9 ticks all on held Armory crypt_guard. Preserve actual sweep telegraph and rules. Q04a isolated branch `qa/quality-q04-held-impact` head `08babf41d64bd9443b01b84d9d441c429232767d`, [native A/B 48492846810](https://github.com/zampolit73/Misdeal/actions/runs/48492846810) queued: exact opted-in guard only, horizontal recoil factor 0.4→0.9 using existing tween. Two natural layouts × A/B; exact mechanical/pose/phase/ordered event gate, no vertical or scale drift or new HP intersections, positive held impact and strictly bounded visual difference. Candidate untested locally and unapproved; main gameplay unchanged. Next verify native videos/ledger, evaluate impact at 1×; then sound/remaining movement quality. Armory caption ownership, Kennels teardown and complete campaign checks remain open.

**Q03e evidence / Q03f temporal candidate (2026-12-10):** [B2 native 48489024158](https://github.com/zampolit73/Misdeal/actions/runs/48489024158) 2/2 green. Independently verified both published ZIP digests, 20 manifest entries, 654+768 exact mechanical frame rows and 32+38 exact ordered events per side. Packed/spread HP/body 486/35→0/0, caption/body 486/233→0/0, caption/caption 0/0, ownership-risk frames 67/106→0/0 (B1 165/164). However max leader displacement 131.85/57.80 px (A 22/22; B1 88/44). Per consecutive live visible actor pair, HP offset relative to actor position jumps >=25 px: A 0/0, B2 12/22; >=50 px B2 3/1, max 66.04/56.01. Sampled native A/B2 montage, approximate movie frame indexing, not full-speed/audio approval. Keep A in live game. B3 QA-only on `qa/quality-q03-mill-caption` at `825812c520394031e2c2a6de6d64797ded15ab3c`, [native run 48489981632](https://github.com/zampolit73/Misdeal/actions/runs/48489981632) in progress. Same collision/owner priority, candidate retention relative to actor and movement penalty plus stronger authored-anchor preference; previous slot only eligible when collision-free. B3 not validated. Next check exact mechanics, zero intersections/ownership risks, reduction of >=25px jumps and maximum leader vs B2; review native motion. No main gameplay changes. Armory partial B and Kennels teardown open; do not repeat unrelated matrices; Q04 weight and impact next.

**Q03d evidence / Q03e owner-aware HP candidate (2026-12-10):** [Q03b rerun 48487022134](https://github.com/zampolit73/Misdeal/actions/runs/48487022134) 6/6 native jobs green, six silent 60fps artifacts uploaded. [Q03d A/B 48487400800](https://github.com/zampolit73/Misdeal/actions/runs/48487400800) 2/2 paired jobs green; both ZIP digests and all 20 evidence file hashes verified independently, 654+768 frame rows per side and 32+38 ordered events exactly equal. Packed HP/body A→B 486/486→0; spread 35/600→0; all caption/body 486+233→0, caption/caption 0→0. But ownership risk frames packed 67→165, spread 106→164; max leader 22→88 / 22→44 px. Six paired A/B sampled movie frames per policy reviewed (approximate movie indexing); crowded Mage/Ranger captions ambiguous, no full-speed/audio approval. Reject B1 for promotion; retain A in live game. Isolated B2 at `c07eb47a1a96e452a2102ffcf261f5ad71f57600` on `qa/quality-q03-mill-caption` only: intercept actual HP requests, keep silhouette reservations and safe inherited fallback, search around own ink, prioritize avoiding wrong-nearest-owner risk then own gap/anchor displacement. Names/float readouts and mechanics unchanged; no local Godot test. [B2 native A/B 48489024158](https://github.com/zampolit73/Misdeal/actions/runs/48489024158) started; B in this new run means B2, older B1 artifact remains immutable. Next verify exact mechanics, no new intersections, ownership risk no worse than A, shorter leaders and stable visual placement; review actual videos before any promotion, finish Armory ownership, then Q04 weight/impact. Kennels shutdown and full campaign checks still open.

**Q03a native scale result (2026-12-10):** [review and next gate](docs/qa/QUALITY_COMBAT_VISUAL_Q03_RESULT.md). 30/30 real frozen native PNGs, 10 matched setups, zero capture failures. A/B/C body AABB pair counts 4/8/8, HP/body 0/1/6. Keep canonical A globally; reject global +20%, hold +10% Kennels as isolated candidate only (no owner approval). Armory crowding and long label leaders, Mill Mage staff/bar conflict: investigate presentation and motion rather than blanket enlargement. Next Q03b native 1× packed combat review with same real ledger, not redraw/rollout. Source run 48479215705, artifact 16370780037; Q03a experiment branch unchanged. No production gameplay/art changes.

**Q02 accepted (2026-12-10, scoped Act I safeguards):** PR #165 merged at `d768ab82bde5ae5fef44cfbba1f7090cb85c7080`. [Acceptance](docs/QUALITY_CAMPAIGN_Q02.md): 489/489 GUT (7 new tests), scoped native Smoke 48478055592 and Court 48478055658 green. Not full three-protagonist campaign/restart or commercial acceptance; separate memory/archive, intermediate reward, camp/protagonist checkpoints remain follow-up. Q03a active on separate branch `qa/quality-q03-visual-pilot`, head `1ae5bf4c601f2260b078112eb22dc38bafea1341`, [capture run 48479215705](https://github.com/zampolit73/Misdeal/actions/runs/48479215705). 10 frozen native placements × A/B/C; pending actual captures, no art approval. Next: inspect native artifact and measurements, reject harmful candidates, then 1× combat review. Q03 has no production changes.

**Q02e — Q01 accepted; scene transition retry candidate (2026-12-10):** Q01 #164 merged into main `ae571adfa42354ab2c5ec1123e0e9cd3c0813914`; [full acceptance](docs/QUALITY_STABILITY_Q01.md), 482/482 GUT and both Armory gates green. Q02d Smoke 48408677791 failed collection due to stray Markdown in Table test; 487 collected tests passed (5 new), corrected without dropping assertions. Q02e [scope and gate](docs/QUALITY_CAMPAIGN_Q02.md): missing/failed PackedScene leaves source intact and retries original route only; no card or reward replay. PR #165 retargeted to main; new candidate, CI pending, no art/schema/balance changes.

**Q02d — Act I battle outcome checkpoint guard (2026-12-10; stacked candidate, NOT RUN):** [scope and gate](docs/QUALITY_CAMPAIGN_Q02.md). Victory, newly offered Last Deal, terminal defeat and explicit refusal wait for persisted checkpoints; retry writes the already-computed result only. Paid Last Deal rollback preserved. Retry above ResultOverlay, below pause menu; repeated action signals guarded. Three real battle-result fault cases added. No combat math, art, schema or Act II change. PR #165 still draft; Q01 #164 full smoke pending. Transition recovery and native verification remain open.

**Q02c — event/reward outcome save retry (2026-12-10; stacked candidate, NOT RUN):** [scope and gate](docs/QUALITY_CAMPAIGN_Q02.md). Act I event and final Reward completion keep the already-calculated result locked on save failure; retry writes only the checkpoint, never reruns effects, reward, RNG or completion. Existing SystemDialog materials reused, Escape leaves existing pause/load/menu route available. Relic receipt and onward navigation wait for successful save. Two real scene fault cases added. Q02b/c remain draft PR #165 stacked on Q01 #164; battle result and scene-load failure remain open. No schema, balance, art or Act II changes.

**Q02b — Table pre-choice save guard (2026-12-10; stacked candidate, NOT RUN):** [scope and next gate](docs/QUALITY_CAMPAIGN_Q02.md). On a fresh Act I card choice, require successful pre-choice save before any deck/mark mutation. Preserve offers, selection and visible error on write failure; allow retry without double payment. Existing active-card continuation unchanged (TABLE cannot encode active card). Real Table GUT fault injection added. No art, balance, save schema, or Act II changes. Branch `qa/quality-q02-campaign-reliability` based on Q01c; wait for Q01 merge/full CI before integration. Remaining event/reward/battle completion and transition recovery not implemented.

**Quality Stability Q01c (2026-12-10) — PR #164, candidate:** [evidence and gate](docs/QUALITY_STABILITY_Q01.md). Q01b pressure CI PASS 16/18 exact pairs, 2 explicit exclusions, 6/6 Python regression tests; campaign PASS 15/15 (30 routes). Full smoke still pending. Q01c isolates both historical concept references from editor import with original blobs untouched, complete-checkout direct-reference/hash guard, registered empty import marker. Original incomplete JPEG recovery remains an archival issue. No gameplay/art changes, release clearance or merge. Verify guard/import/full smoke and Armory checks on final head before Q02.

**Quality Stability Q01b (2026-12-10) — PR #164 candidate:** [evidence and gate](docs/QUALITY_STABILITY_Q01.md). Q01a campaign CI 15/15 eligible (30 routes), GUT step green (overall smoke pending). Pressure 36 logs: 16 exact ordinary target pairs, 2 exact no-eligible pairs at III, no silent seed replacement. Q01b guards deferred quit and validates excluded draws strictly; matched=false and original minimum 15 preserved. Added verifier regression cases. Fresh CI pending; three animated WebP import errors gone, incomplete concept JPG remains. Main unchanged; no gameplay/art changes.

**Quality Stability Q01a (2026-12-10) — candidate, CI pending:** [implementation, evidence and next gate](docs/QUALITY_STABILITY_Q01.md). Pins all 24 Act I encounter IDs/base arenas (16 arenas, Kennels→crypt), preserves existing FX/original-art comparisons. Historical Armory target selection excludes canonical special encounters only at the compared slot; same 18/15 predeclared cohorts, prefix policy, production dispatch, verifier thresholds and all reward/Continue/Last Deal checks retained. Both Armory workflows gain narrow PR triggers. Three animated QA WebP files isolated from Godot import using `.gdignore`; original bytes untouched. Legacy concept JPEG has no EOI, no alternate named-path revision found; unresolved. No gameplay, deck, art, save schema or balance change. Next: confirm focused/full GUT and both Armory CI, inspect exact import logs; explicit no-eligible is not a pass. Continue Q02 only after technical gate; existing registered Kennels 5.11 owner gate unchanged.

**Combat Diversity 5.10 — independent Guard Kennels registration (2026-12-07):** [implementation, evidence and next gate](docs/COMBAT_DIVERSITY_5_10.md). Exact selected B card/arena, distinct card/encounter and two archive roles; both hounds 93 base HP (+50% only), handler 74, original timing/visuals. F6 `diversity510` real two-card III/IV and Continue with isolated save files; direct lookup/rejection, actual victory/reward/defeat/paid Last Deal/restart local 12 phases/353 checks. Original 5.5 228/228, 508 F6 routes, HP replay 54/54; natural 5.9 strict CI 47863077115 green and local 27/27 replay same target losses 28.459/13.680/19.797%. Old 5.5 native green, headless CSV import abort before tests; exclude evidence-only CSV folder from Godot import. New independent headless/native CI pending; known shutdown warnings, commercial/other release gates open. Ordinary F5 deck remains 46, eligibility III+, no alias/schema/stat/art change or mandatory slot. Next owner review and new green real-flow CI, then separate 5.11 live draw policy.

**Combat Diversity 5.9 — natural III Kennels campaign pressure (2026-12-07):** [three-way evidence and next gate](docs/COMBAT_DIVERSITY_5_9.md). Local 27/27 terminal routes, 9/9 exact triples, 18/18 control/B 5.6 attempt ledgers identical. Normal/B/+50 mean carried HP loss 28.459/13.680/19.797%, all 9/9 target wins each, zero downs; +50 increases loss in 5/9 (4 equal), 5 solo/4 duo/1 wounded wins, 13 warnings/11 launches/10 contacts/1 intercept. Real Main Continue→reward→single resolution 27/27, 21 downstream paid retries; divergent later offers preclude causal XIII conclusions. Local F6 replay 54/54 and manual 5.5 228/228 (10 phases), Court 46-card expectation repair and genuine route pass. Prior 5.8 CI pressure/tactics/manual/progression green; branch 5.9 CI 47861211589 all 27 process exits pass but strict verifier fails unexpected engine error (artifact download 503), error reporting improved, new replay pending. No F5/pool/art/schema/shared stats change. +50 candidate recommended for player review, then independent registration only after approval and strict CI; no mandatory slot.

**Combat Diversity 5.8 — Kennels one-axis pressure (2026-12-07):** [experiment and next gate](docs/COMBAT_DIVERSITY_5_8.md). F6 `diversity58` +25%/+50% hound HP, exact living B, original `diversity52`. 324/324 wins across 27 real III profiles × 2 layouts × 3 HP settings × 2 plans; 10257/10257 runtime checks, 1668 correct enemy contacts, zero caption errors, 54/54 exact original default damage ledgers vs 5.7. Default mean loss 12.738→14.722→17.138%; +50% 24/24 solo and 14/14 wounded wins, no downs. Staged Hunt mean 23.296/25.047/27.462%, +50% solo max loss 97.576% (1.6HP left), no benefit vs matched default. 503 F6 routes, same-session HP/bar/replay/isolation 54/54. 5.7 tactical, 5.5 manual native/headless, 5.3 slot and 5.6 actual paired replay green on dfe62c3f; two separate Armory progression/wounded verifiers red, investigate before release. New 5.8 replay pending. Recommend +50% for bounded 5.9 actual paired III campaign QA vs original B and ordinary encounter, then player review and independent registration; no F5/deck/save/timing/art/global stat change or mandatory slot.

**Combat Diversity 5.7 — real pre-III Kennels tactical counterplay (2026-12-07):** [cohort, paired tactics and next gate](docs/COMBAT_DIVERSITY_5_7.md). 27 authentic III profiles (9 from 5.6 + 18 predeclared real two-card prefixes, 7 wounded/15 duo), 176 actual B fights/5395 checks/1258 correct contacts, zero caption errors. Default 54/54 wins, mean carried human loss 12.738%; offset 13.847% (0 misses); direct handler Hunt 52/54, 11 downs, 55.639% (15 handler-death cancellations); screen 14/14, 13.446% vs matched 10.908%, all 15 contacts to knight and 8 ranged→knight intercepts (layout 0 only). Fixed missing post-resolution Well save; all 18 prefixes exact replay, seed 30114 retains real rescued mage. Shortened QA hint to fit: local manual 10/10, 228 checks with terminal repair; prior 5.5 CI hint check failure and 5.6 36 terminal routes but one dummy renderer reward texture error remain explicit; new replay pending. Selected B, timings, F5/deck/stats/art/schema unchanged. III provisional; next 5.8 isolated staged split orders and one-variable pressure A/B vs frozen B, preserve solo/wounded fairness, then actual paired III and owner review before registration.

**Combat Diversity 5.6 — natural III/IV Kennels comparison (2026-12-07):** [actual paired routes, pressure and limits](docs/COMBAT_DIVERSITY_5_6.md). Local 36/36 terminal routes, 18/18 exact eligible pairs (9+9), all target wins, real Continue/rewards and 26 downstream paid retries. Mean human carried HP loss control→Kennels III 28.459→13.680%, IV 30.210→9.813%; net after reward 16.352→8.107% / 9.954→−0.022%; XIII wins 8→4 but 0/18 identical downstream paths. 26 warnings/19 launches/15 contacts, no natural default-plan intercepts; III provisional, not approved. Terminal QA action fixed: stress 73/73, 501 F6 routes, unchanged living B 692/692; teardown warnings remain, prior native 5.5 queued. New exact replay pending. No F5/deck/stats/art/schema change. Next 5.7 wounded and alternate III warning-aware tactical counterplay/pressure comparison before any production identity or slot.

**Combat Diversity 5.5 — isolated Guard Kennels campaign trial (2026-12-07):** [route, evidence and next gate](docs/COMBAT_DIVERSITY_5_5.md). F6 Act I/БОЙ `diversity55`: separate III/IV start and Continue, both formations/full HP or 1 HP stress; selected card B in real DS3, original roles and living courtyard B, real reward/paid Last Deal/restart. Local 226/226 over ten independent processes, 501 F6 routes, gallery 19/19, Armory offer control 22/22; 5.4 headless/native CI 47847386182 green. Shutdown warnings recorded; new native CI pending. Temporary neutral bone_swarm alias only in owned debug saves; unchanged F5/pool/stats/art/schema, synthetic prefix not natural history. Next 5.6 matched natural-previous-route III/IV and downstream comparison, then owner review before production registration.

**Combat Diversity 5.4 — selected Kennels card B (2026-12-07):** [source, F6 and evidence](docs/COMBAT_DIVERSITY_5_4.md). Original 1604×981 generated PNG recovered and verified against owner WebP; full composition lossless 448×274 runtime, QA-only card, actual DS3 `diversity54` gallery and LMB/RMB full reader. Local Godot 4.7.2 import, 19/19 checks and full-history rights DEV 860/860 zero errors (eight legacy warnings). Exact invocation not recovered; strict commercial gate separate. Native CI pending. No F5, mechanics, stats, save or deck change; next real isolated III/IV campaign/Last Deal/restart gate.

**Combat Diversity 5.3a — post-Armory regression expectation repair (2026-12-07):** [evidence and gate](docs/COMBAT_DIVERSITY_5_3.md#53a--repair-post-armory-regression-expectations). Focused 5.3 pressure green (1,950 checks; 60/60 wins, 10.901% mean carried HP loss, 15.008% early). Owner selected independent Kennels card illustration B; exact source hash recorded, generation provenance/import pending. Broad GUT on `1b77fd4` 478/482: repair stale 45→46 ordinary cards (+XIII) and 22→23 distinct Act I encounters, preserve uniqueness, historical resources, actual FX/damage and roster checks. New full rerun pending. No gameplay/F5 or assets changed. Next isolate III/IV campaign slot, Last Deal/restart and approved card binding after provenance recovery.

**Combat Diversity 5.3 — real pre-slot Kennels pressure (2026-12-07):** [cohort and gate](docs/COMBAT_DIVERSITY_5_3.md). 5.2 selected living B green on `31c694a` / run 47838348922: 692/692 headless, 574/574 native, 24 fights/12 exact pairs, 76/76 contacts, 74 native battle frames, both local shader regions varied and protected floor exact, 12s loop delta 0.0, zero caption errors. New 5.3 runner reuses authentic 15 pre-slot profiles: 60 actual B fights (II–III/VI–VII/IX–XI, two layouts, packed Assault/spread Hunt), 28 fresh original native contexts, matched carried health/build, full ledger and verifier. CI pending; no slot/stat/card pool/F5 change. Next read pressure summary, isolated actual slot/Last Deal gate and independent card art.

**Combat Diversity 5.2 — selected Kennels courtyard living QA variant (2026-12-07):** [implementation and evidence](docs/COMBAT_DIVERSITY_5_2.md). F6 `diversity52` both layouts, exact approved B unchanged under `diversity50`. New original plate-local 12s shader: anchored interior burgundy cloth motion and painted lantern light only; no change below y300, no new sprites, particles, combat RNG or F5. Prior 5.0 retry 47835204974 on `d7dc14f` green: 956/956 headless (24 fights/16 exact pairs), 720/720 native (12/8), 114/114 contacts, zero caption collisions/ownership errors. 5.2 local isolated shader import OK; local native X socket blocked; full project native/headless CI pending (16/8 fights, locality, lifecycle, seamless cycle). Next validate 1× moving arena and actual slot pressure/card/save gates.

**Combat Diversity 5.1 — owner-selected Kennels arena B (2026-12-07):** [decision and next gate](docs/COMBAT_DIVERSITY_5_0.md#51--owner-selected-b). Owner chose exact B “Караульный двор” from the 5.0 matched original-role arena review. F6 `diversity50` leads with B marked selected; A/C, both layouts, all exact existing plates, the original actor candidates and sequential B lunge remain unchanged. This approves the background, not new motion, role art, campaign balance or deck insertion. Next: scoped local living profile on B only, compare static/live in both layouts, then actual campaign pressure/card/save gates. 5.0 paired job 146684171222 failed on Godot import double-free before any battle; retry requested. Armory 4.13b normal Table→Battle→Reward→IV checks passed headless/native on `5b180db` ([run 47834516662](https://github.com/zampolit73/Misdeal/actions/runs/47834516662)); its live deck remains enabled.

**Combat Diversity 5.0 — Kennels original-role arena comparison (2026-12-07):** [review and gate](docs/COMBAT_DIVERSITY_5_0.md). F6 `diversity50` A stone stalls / B guard courtyard / C ruined breach; exact existing 1.7 plates, original 3.7 two hounds + keeper, fixed B mechanic and both layouts. No inferred selection, new media or F5/roster/save changes. Reuse matched natural audit and native capture with 24 headless / 12 native cases; CI pending. Next owner D168 arena selection, then scoped living profile/pressure/card/save gates. Armory 4.13b normal-route retry remains independent.

**Combat Diversity 4.13b — observed live deck policy and fixture repair:** [exact results](docs/COMBAT_DIVERSITY_4_13.md#413b--verified-policy-and-repair-of-the-normal-route-fixture). On `e2f7bf6` 12,398/12,398 model checks, 288 runs, 171 Armory first offers III 99/IV 72, 117 chosen/54 rejected/60 held and all 60 returned (3 intervention slots). Separate actual normal-route test failed before Table due to contradictory seed filter (mark always II/III); allow actual pending memory line and retain the no-active-mark/no-modal gate. No gameplay change in 4.13b; real Table retry pending. D260 and older legacy import failures confirmed engine double-free exit 134; D260 retry requested.

**Combat Diversity 4.13 — live Armory (2026-12-07):** [promotion and evidence](docs/COMBAT_DIVERSITY_4_13.md). Registered III route passed headless/native on `ddb56e29`. New F5 runs now include `cursed_armory` exactly once (tier 0, eligible from III), without removing Bone Swarm or changing prior saved decks. Preserve guaranteed Fate Hold return against immediate Wizard replacement; otherwise existing deal logic unchanged. 288-seed-policy cohort and normal-profile native/headless route workflow added; 4.13 CI pending, no claim of global strict readiness. Old trial headless import failed on 4.12a while native passed; recheck on new revision.

**Combat Diversity 4.12a — registered Armory route (2026-12-07):** [integration and gate](docs/COMBAT_DIVERSITY_4_12.md). Independent `cursed_armory` card/encounter, three distinct unit Resources and archive IDs, exact owner-approved A card, B living forge/110° combat. F6 `diversity412` opens a synthetic III two-card offer or Continue in a dedicated profile. Real canonical battle checkpoint routes to the new scene by matching card + encounter, not QA alias; III is earliest eligible. Normal F5 deck deliberately unchanged until headless/native real-flow tests (including restart, reward, Last Deal) pass. No save-schema bump or forced migration. Existing 4.9–4.11 QA routes preserved.

**Combat Diversity 4.11.1 — owner-approved Armory card A (2026-12-07):** [decision and binding](docs/COMBAT_DIVERSITY_4_11.md#4111--owner-approved-a). Owner selected exact A “Awakening”. The real isolated III/IV QA card now references the registered 448×274 A runtime directly, no art regeneration or crop change. F6 `diversity411` marks A approved; B/C and original temporary crop preserved separately. F6 `diversity49` actual table uses A, including the real RMB reader. Regression extended to exact texture/resource, reader close without resolving, pre-choice save and restart, existing reward/defeat/retry paths. New CI pending. Exact 4.11 gallery and manual campaign headless/native green, DEV inventory 855/855 zero errors; strict release still 10 legacy/evidence findings, no publication. No F5/card pool/schema/combat changes; selected forge B and 110° unchanged. Next 4.12 separate permanent identity and controlled III slot integration, keep IV comparison.

**Combat Diversity 4.11 — original Armory card art A/B/C:** [review and evidence](docs/COMBAT_DIVERSITY_4_11.md). F6 `diversity411` / КАРТЫ: three original candidate illustrations plus current temporary crop in actual DS3 card and full reader; exact lossless master/runtime provenance and prompts. A recommended, B hammer grip potentially ambiguous, owner selection pending. Local 26/26 checks, 489 routes, no script errors, native CI pending. Prior exact 4.10 player-reviewable native/headless and natural pressure workflows green, plus living forge, slot/campaign, arenas and roles. No F5, card resource, pool, save, role, selected B arena or 110° mechanic change. Next owner art choice, 4.11.1 isolated actual table/RMB art binding and review, then separate 4.12 permanent identity/controlled III integration decision, IV retained for comparison. Preserve 12+XIII and other approved choices.

**Combat Diversity 4.10 — natural pressure and Armory readability:** [report and evidence](docs/COMBAT_DIVERSITY_4_10.md). 36 actual combat-first prefix routes, 36 target wins, real Main Continue and reward/table checkpoints; 17/18 strictly matched pairs (IV Ranger seed 29005 diverged on target RNG, retained and separate sequential replay matched). III control→forge carried HP removed 23.18→21.84%, IV 27.51→19.53%; 5 naturally wounded matched profiles (min 64.45%), no target defeat or relic at entry. Recommend provisional III, keep IV comparison; no blind stat/timing/art changes. Compact actual QA card and 110°/1.1s warning/1.6s +25% recovery guidance, scoped A/C correct. Prior exact 4.9 native CI 47819694532: 162/162, 15 decoded PNGs, artifact hash verified; headless prematurely timed out during async loading, observer deadline/wall yield fixed only. Local retest 158/158 with two CPUs, no script errors; native/headless new CI pending, cleanup warnings remain. Prior full paired/slot/forge/pointer checks green. No F5 promotion; next 4.11 original card illustration and DS3/F6 review, then actual card/encounter identity and safe pool integration. Preserve 12+XIII, selected B art/110°/roles and other approved choices.

**Combat Diversity 4.9 — player-reviewable isolated Armory campaign:** [guide and evidence](docs/COMBAT_DIVERSITY_4_9.md). F6 `diversity49`: III/IV new and resume, selectable named card, centre/lower-line layout, normal/1 HP stress fixture. Independent persistent save/memory/archive per slot, real table/battle/reward/Last Deal/Main Continue; guarded QA card/arena alias, temporary B crop rather than approved final card art. 147/147 checks in 8 separate local headless processes: both positions win, real Reward and table restarts, IV natural combat loss from explicit 1 HP fixture, actual 15 max-HP payment, paid retry restart and second defeat; player profile unchanged. F6 488 routes, ordinary Act I and preceding alternate forge retests green; prior 4.8 paired CI 47817122666 and F5 native 47817122511 green. Native 4.9 CI and owner moving-art/play review pending; immediate-quit Godot shutdown warnings remain. No F5/pool/schema/rules/stat promotion. Next 4.10 owner review/readability and natural pressure III vs IV, candidate-specific card illustration and slot decision before promotion; preserve F5 12+XIII and other approved choices.

**Combat Diversity 4.8 — actual Armory campaign progression trial:** [report and paired evidence](docs/COMBAT_DIVERSITY_4_8.md). 15 matched pairs/30 full terminal routes, all heroes, III (6) and IV (9), both layouts (alternate once at III), all 30 target wins, 30 validated victory saves/real Main Continue/reward/card resolutions. Relative starting human-HP loss control→forge III 35.32→23.75%, IV 34.35→21.90%; XIII wins 8→9, 7+7 actual downstream paid Last Deals and same-card retry. Dedicated debug/headless/temp-save route only, original identity/formation cache and reward/save flow retained; no F5/pool/card/art promotion. Target defeat/Last Deal and alternate IV remain untested; new CI pending. F6 484 routes + normal control + alternate forge retest green. Exact prior 4.7.2 living native CI 47814928958 success, 22 independently verified native PNGs, 4337/4337 checks, zero caption errors; sampled stills only, owner moving-art review open. DEV 844/844 zero errors, strict release 10 legacy. Next 4.9 player-reviewable isolated trial with candidate card identity, real failure/retry/restart and pressure gate, then decision III/IV before promotion. Preserve F5/12+XIII, Battery/Orchard B, Kennels alternatives and 14.4.

**Combat Diversity 4.7.2 — selected forge B living QA candidate:** [implementation and evidence](docs/COMBAT_DIVERSITY_4_7_2.md). F6 `diversity472` both layouts, exact approved static B retained under `diversity45`. Original local 8s forge shader, source-gated flame tips/limited warm light/three small embers inside x178–326 y187–298, no floor/prop displacement/old mask/shared shader or gameplay RNG. Existing backdrop clock/toggle/pause/result freeze used. Local Godot 4.7.2, 484 routes, 9868/9868 checks, 4/4 exact whole 4.4 rows, 19953 captions/0 errors; new native CI pending (no local display). 4.7 exact slot CI and all eight 4.7.1 workflows green. Next native 1× inspection/owner acceptance then 4.8 isolated III–IV actual slot/progression trial, no F5/card/reward/HP/save or arena/audio ID change. Preserve 12+XIII, Battery/Orchard B, Kennels alternatives and 14.4.

**Combat Diversity 4.7.1 — owner-selected Armory forge B (2026-12-07):** Owner supplied the 4.5 forge image (hearth, anvil, rear workbench, window, armor shelves) and chose it. [Selected art and updated gate](docs/COMBAT_DIVERSITY_4_5.md). F6 `diversity45` now leads with B marked selected; A/C, both formations, original static B texture and 110° mechanics unchanged. Godot 4.7.2 F6 smoke 483 routes, arena 16/16 exact cases and 39507/39507 checks. This approval covers the exact background, not campaign insertion or a new living effect. Next: restrained forge living profile on selected plate only, native 1× readability, then 4.8 isolated III–IV slot/progression comparison with the same approved B. Preserve 12+XIII, Battery/Orchard B, Kennels alternatives and 14.4.

**Combat Diversity 4.7 — actual Act I Armory pre-slot pressure:** [report and exact evidence](docs/COMBAT_DIVERSITY_4_7.md). 12 ordinary terminal routes (8 XIII wins/4 defeats); 15 authentic pre-slot profiles (14 battle starts + 1 table checkpoint), 180 real A/B fights/90 exact pairs, 397745/397745, 180 wins, 4/4 human downs for A/B, no stat drift or caption intersections. Selected B mean carried human HP loss early/mid/late 31.2/23.3/23.9%; eight native encounter context controls (16 real fights, 12 wins, 207/207 and exact repeat), native mean early/mid/late 20.2/59.4/68.9% vs matched B 35.7/29.0/26.5%. Provisional early ordinary candidate, test III–IV in QA-only actual campaign slot swap with downstream comparisons before promotion; IV not yet sampled. No F5/card/stats/asset change or arena selection (4.5 forge B recommended, not selected). New exact CI pending; native 1×/owner gate remains. Preserve 12+XIII, Battery/Orchard B, Kennels alternatives, 14.4.

**Combat Diversity 4.6 — Armory inherited pressure and verified native evidence:** [report and 72 actual cases](docs/COMBAT_DIVERSITY_4_6.md). Godot 4.7.2, 24 matched A/B/C triples, 140647/140647, no historical stat drift, all wins; solo recorded Ranger 0 loss/0 B/C warnings, wounded trio B 403.4 HP loss/3 Knight downs vs A 370/4, full trio B 508/0. B/C final HP identical all 24; no credible slot balance yet, keep selected 110° B. 4.5 native CI 47803670704 all 4 jobs green, independently verified 30 PNGs/3 ZIPs, 12753/12753, 0 caption errors. 4.4 motion 47801658187 all 9 jobs green, two directional B ZIPs and 511/476 decoded frames at 60 fps independently verified, 3 hammer gaps 0.19/0.08/0.06 px; sampled stills, not normal-speed player approval. Exact 4.5 rights artifact DEV 843/843, 0 errors; strict release 10 legacy. New existing-CI pressure regression pending. Next owner exact arena choice (B forge recommended not selected), living profile, actual pre-slot cohorts/card and campaign gates. No runtime/F5/12+XIII/approved art/save/reward/identity change; retain Battery/Orchard B, Kennels alternatives and 14.4.

**Combat Diversity 4.5 — Cursed Armory original arena A/B/C:** [implementation and evidence](docs/COMBAT_DIVERSITY_4_5.md). Three distinct original static plates, exact archived masters and prompts. F6 `diversity45` both formations; D168 owner selection pending (B forge recommended, not selected), `diversity44` temporary and `diversity42` mechanic controls retained. Identical selected 110° B + 4.4 directional hammer, old arena mask removed locally only. 39507/39507, 16/16 entire 4.4 per-case rows exact, 12 new matched fights, 8 identical actual preparation texture/transform records; 79812 captions/0 errors, 483 routes, pointer 1457/1457. 4.3 six native movie CI green, independent B download blocked 503; 4.4 pointer/Kennels/Court/galleries green, directional movie queued. Exact-HEAD DEV delta 12/12, 843 registered, zero errors; prior 4.4 full-history DEV green, 14.4 strict release 10 legacy findings. New native six-case arena capture pending. Next owner chooses exact backdrop, native review then living profile and inherited pressure/slot gate; no campaign promotion. Preserve F5/12+XIII, Battery/Orchard B and Kennels alternatives.

**Combat Diversity 4.4 — Armorer B directional hammer contact:** [implementation/evidence](docs/COMBAT_DIVERSITY_4_4.md). Four original anchored contact/follow-through cels, strict QA instance-local lower close/far clip selection at real strike; original B 110° and all other mechanics unchanged. F6 `diversity44` candidate, both layouts; `diversity42` A/B/C retained. 40/40 exact cases, 109032/109032; 84 hammer hits median painted gap 15.01→0.185px, >20px 15→0, ≤3px 20→75; far55/close1, canonical unchanged. 480 routes, pointer 980/980, Kennels 1495/1495, full original Armory 284508/284508, 216/216 historical rows exact. Native continuous verification pending; 4.3 prior native pointer/Armory/Kennels/Court green. Source + hashes registered, exact-HEAD DEV delta clean, shallow historic validator unavailable; 14.4 release unchanged. Next inspect continuous native motion and present original Armory arena A/B/C under D168; no arena or campaign promotion. Retain F5/12+XIII, Battery/Orchard B, Kennels alternatives.

**Combat Diversity 4.3 — selected Armory B natural motion:** [implementation and evidence](docs/COMBAT_DIVERSITY_4_3.md). QA original-only opt-in stop-pose correction including stationary hit-stop; 285 extended walking frames → 0, max 11→2. Godot 4.7.2 headless 108960/108960, 40/40 exact 4.2 cases, 24932 samples/22691 horizontal walk samples/0 wrong facing, 120 full death clips, 223 ordinary and 62 sweep hits with actual contact; 154726 captions/0 intersections. Full Armory 284508/284508, 216/216 historical compact rows exact, 108 matched pairs; Kennels 1495/1495 and pointer 821/821. Prior native 4.2 exact selected-base CI 47796226281 SUCCESS, 94 PNGs independently hash/decode verified; full 216 headless rows identical. Physical contact: armorer median gap 15.01px/max 24.82, 15/84 >20px; plate and watchman much closer. Do not alter mechanical 110° B, roots, stats or hide gap with VFX. Six actual native 60fps Movie Maker cases pending CI; next review video, targeted authored armorer contact then original arena A/B/C. No campaign/F5/12+XIII, media, rewards/saves or other role changes; retain Battery/Orchard B, Kennels alternatives and 14.4.

**Combat Diversity 4.2 — owner selection (2026-12-07):** B, the original 110° sweep, selected after owner reported the F6 battle preview was OK and preferred the 110° swing. `diversity42` lists B first and explicitly marks it selected; ordinary A and narrow 70° C remain QA controls, both formations retained. Three previously selected B role atlases unchanged. No changes to the actual hazard, animation timing, stats, art, arena or campaign. Godot 4.7.2 F6 smoke passed all 479 live routes including selection/order/alternative assertions. Next 4.3: prioritize the selected B for native motion/contact review and preserve A/C comparison; 4.2 native CI still pending at selection. Temporary Iron Wall is not an arena approval; balance, inherited pressure and D168 campaign/slot gates remain open. Preserve F5/12+XIII, Battery/Orchard B, Kennels alternatives and 14.4.

**Combat Diversity 4.2 — original Armory roles in real matched A/B/C fights:** [implementation, evidence and next gate](docs/COMBAT_DIVERSITY_4_2.md). New F6 I/БОЙ `diversity42`, both layouts; 3 selected B atlases, exact old mechanical controls, temporary Iron Wall. Opt-in wide cell/sole, real ordinary and sweep contact cel 3, authoritative warning/sector/follow-through, joined names/HP. Local Godot 4.7.2 284508/284508, 216 fights/108 exact pairs including per-tick motion/membership and ordered damage; 752 ordinary hits, 108 sweep resolutions and 118 victim losses with correct pose/side; 426462 readouts/0 body intersections. Legacy Armory 1395/1395, 108 historical rows exact; Kennels 1495/1495; pointer 821/821, 479 F6 routes. Prior 4.1 native watchman 1686/1686, independent ZIP and 25 frame hashes/decode verified; rights DEV 825/825, strict release still 10 legacy findings. New native CI pending; next 4.3 normal-speed 1× motion, physical weapon reach/sector/readout review before D168. Preserve F5/12+XIII, Battery/Orchard B, Kennels alternatives and 14.4.

**Combat Diversity 4.1 — Armory original watchman B:** [candidate, tests and next gate](docs/COMBAT_DIVERSITY_4_1.md). Third owner-selected B role, 25 original poses / all three total 75; 960×520 strict padded atlas and matched polished stand-in scale, F6 I/АНИМАЦИИ `diversity41`, isolated 1×/3× gallery. Godot 4.7.2 headless 1635/1635 for each of three roles, 476 F6 routes. Verified prior 4.0 native armorer CI 1682/1682, independently checked ZIP and all 25 PNG hashes/decodes, Court/Kennels green; broad/mechanics pending at check, dev rights 819/819 zero errors, strict release still 10 legacy findings. Three-gallery native CI pending. Next 4.2 real matched A/B/C Armory with all three original B roles; no art, battle or mechanic promotion, preserve F5/12+XIII, Battery/Orchard B, Kennels alternatives and 14.4.

**Combat Diversity 4.0 — Armory original armorer B:** [candidate, tests and next gate](docs/COMBAT_DIVERSITY_4_0.md). Original 25 cels plus targeted nine grip-correction authored poses; select 16 original + 9 corrected, preserve both sources. 960×520 strict padded atlas, original stand-in height, F6 I/АНИМАЦИИ `diversity40`, isolated 1×/3× gallery. Godot 4.7.2 headless armorer 1631/1631 + plate 1631/1631, 475 F6 routes. Prior 3.9 exact native plate 1682/1682, all 25 PNG hashes/decode and ZIP independently verified; broad/mechanics/Court/Kennels green, dev rights 811/811 zero errors, strict release still 10 legacy findings. New armorer native CI pending. Next B watchman, then actual matched Armory preview; preserve F5/12+XIII, Battery/Orchard B, Kennels alternatives and 14.4.

**Combat Diversity 3.9 — owner-selected Armory family B / hollow plate:** [candidate, tests and next gate](docs/COMBAT_DIVERSITY_3_9.md). Owner selected B for all three original roles; A/C preserved. 25 distinct hollow armor poses, 960×520 atlas with 160×104 padded cells, full crescent poleaxe and matched stand-in height; F6 I/АНИМАЦИИ `diversity39`. Godot 4.7.2 headless 1631/1631 including actual cadence/one-shot playback, four sprites, sole/painted bounds and no live role registration; 474 F6 routes. Native gallery CI pending. 3.8 broad smoke green; previous full-history dev rights 806/806 zero errors, strict release still 10 legacy findings. Next original B armorer + watchman, then matched native combat; preserve F5/12+XIII, Battery/Orchard B, Kennels alternatives and 14.4.

**Combat Diversity 3.8 — Cursed Armory original role concepts:** [art review, verified native pointer and next gate](docs/COMBAT_DIVERSITY_3_8.md). Three original A/B/C families for hollow armor, armorer and watchman; B recommended, not selected. Exact lossless source/prompt/project-reference hashes registered, source-only; no atlas or runtime/roster/sector change. Prior 3.7 exact native pointer CI 47781193438 SUCCESS 388/388, independent ZIP/19 PNGs and 1280×720 decode verified; Court, QA hub and DS3 native UI green. Remaining native pairs/motion and D168 owner acceptance open. Next D238 complete isolated B role candidates and matched native combat review; preserve F5/12+XIII, Battery/Orchard B, Kennels alternatives and 14.4.

**Combat Diversity 3.7 — stable Kennels target identity:** [fix, exact tests and next gate](docs/COMBAT_DIVERSITY_3_7.md). QA original B/C only: enemy name + HP/badge share one layout block, idle envelope prevents lane jumps, actual name/bar click selects exact enemy; all production defaults retained. Local Godot 4.7.2 pointer 350/350 six routes, 24 label/bar + four marker assignments, 60 stable idle samples per four cases; pair audit 1495/1495, 24 exact pairs, previous 48 rows exact, 3456 linked name samples/0 ownership errors, 48608 captions/0 body intersections, 68/68 contacts. Prior 3.6 native run 47779785470 headless green; three independent MP4 archives verified (522/500/516 decoded 1280×720 60fps frames); other three pending independent verification. New native UI/pair/motion pending. Next remaining native video/readout inspection + D168 then Armory original roles. Preserve F5/12+XIII, Battery/Orchard B, Kennels alternatives and 14.4.

**Combat Diversity 3.6 — Kennels natural motion / stride continuity:** [fix, evidence and native review gate](docs/COMBAT_DIVERSITY_3_6.md). 3.5 exact native pointer CI 47778202820 SUCCESS, 118/118, independently verified 11 PNGs/ZIP digest; open/start visible. Headless 1345/1345, 24 natural pair-art fights/72 enemies/11670 samples, 6302 horizontal walk frames/0 wrong facing, 256 ongoing lunge movement frames (252 walk + 4 true hit), all 72 death clips six cels, 68/68 contacts (14 lunge). Fixed original QA hound stride restart after real damage (WALK 2 → HIT 0 → WALK 3, not 0), 24/24 before/after mechanical cases exact; matched audit 1494/1494, 24 exact full pairs, prior 48 rows unchanged. Six native 60 Hz continuous video cases and ledger CI pending. No art/arena or mechanics acceptance. Next native normal-speed review + caption ownership, D168 gate, then Armory original role concepts. Preserve F5/12+XIII, Battery/Orchard B, Kennels alternatives and 14.4.

**Combat Diversity 3.5 — QA battle input + original Kennels caption lanes:** [hotfix, evidence and next gate](docs/COMBAT_DIVERSITY_3_5.md). User screenshot: QA layer 300 covered compact battle plan layer 40. Automatically suppress toolbar on real visible Battle (incl nested Act II); F7–F11 remain keys, nonbattle toolbar restored. Actual viewport pointer smoke 96/96 four battles incl editor/picker/classic and replay; F6 473. 3.4 exact native CI 47774294958 SUCCESS, independently verified 132 PNGs/ZIP digest, 758/758, 8 exact pairs, 28/28 contacts; all four other CI green. QA-only original pair painted-AABB caption obstacles, names in preparation/target selection not active fight; 1494/1494, 48 prior compact rows exact, 24 full matched pairs, 8814 samples/48608 readouts/0 body intersections, 68/68 contacts. New native pointer and paired artifacts pending. Next verify real 1× readability/motion and D168, preserve F5/12+XIII, Battery/Orchard B, Kennels alternatives and 14.4.

**Combat Diversity 3.4 — original Kennels roles in real isolated B/C fights:** [implementation, natural/fixture evidence and next gate](docs/COMBAT_DIVERSITY_3_4.md). F6 I/БОЙ `diversity34`: B/C exact mechanics, two original hounds + handler on unselected courtyard B, per-instance contact cel 3, grounded sole and revised QA HP/name anchors. Godot 4.7.2 1493/1493, 48 natural fights/24 exact pairs incl ordered damage, position/time and paths; 68/68 real contact images/facing (40 hound incl 14 lunges, 28 handler); 0 natural command frames, separate controlled real warning 40 valid frames. Legacy A/B/C 2262/2262 and 120/120 exact historical rows; F6 473, no save/reward/progress or production role/cache changes. 3.3 native galleries CI 47773077666 success, 50 frames, Court green, dev rights 803/803/0 errors; release still 10 legacy findings. Pair-battle native CI pending; next genuine 1× motion/reach/overlap/command readout and D168 review. Preserve Battery/Orchard B, Kennels alternatives, F5/12+XIII and 14.4.

**Combat Diversity 3.3 — original Kennels handler B candidate:** [full atlas, evidence and next gate](docs/COMBAT_DIVERSITY_3_3.md). 25 full-body poses, coherent cudgel/free command chain, full weapon preserved at exact source split, 576×480 strict atlas, 5 clear cells; both facings ×1/×3 F6 I/АНИМАЦИИ `diversity33`. Hound and handler headless controls PASS, 471 F6 routes; 3.2 exact native gallery 47771710824 SUCCESS (25 frames), Court green, full-history development rights 798/798/0 errors, commercial gate still 10 legacy findings. 3.3 native galleries pending. Two original role candidates (B not selected); no battle, F5, stats or approved-art change. Next isolated pair-art real fight with authoritative contact/command pose and matched mechanics, preserve A/B/C controls, 12+XIII, Battery/Orchard B, 14.4.

**Combat Diversity 3.2 — original Kennels hound B candidate:** [atlas, review and next gate](docs/COMBAT_DIVERSITY_3_2.md). Original 25 distinct full-body poses (4/6/6/3/6), 576×480 lossless atlas / 5 clear slots, fixed scale and sole, source provenance and packing reproducible. F6 I/АНИМАЦИИ `diversity32` isolated preview, both directions ×1/×3; Godot 4.7.2 headless five-state controls/strict loading PASS, 470 F6 routes. Native gallery CI pending; no actual-battle or owner acceptance. B recommended not selected, no existing role or battle change. Next complete matching B handler, then isolated pair battle and physical contact/matched regression; preserve F5/12+XIII, Battery/Orchard B, Kennels alternatives and 14.4 rights lane.

**Combat Diversity 3.1 — Kennels original role concepts / verified native baseline:** [review and evidence](docs/COMBAT_DIVERSITY_3_1.md). Three original A/B/C hound+handler concept families, B recommended (open collar needed for bite), no owner selection or sprite/animation/runtime change. Exact source/prompt and references registered; source-only. Native 3.0 CI 47767131166 SUCCESS: original archive digest, CRC, all 156 PNG hashes and 1280×720 decodes verified, 19 fights. Kennels native sample reviewed, humanoid stand-ins and close-combat label crowding confirmed; B courtyard recommended, not selected. Kennels 2.6 2262/2262 (120 fights), Armory 2.7 1395/1395 (108 fights), all A/B/C win; diagnostic only. Next full D238 original role candidates after concept direction, no micro-approvals; preserve arena alternatives and approved Battery/Orchard B, F5/12+XIII and 14.4 rights lane.

**Combat Diversity 3.0 — native visual baseline:** [review plan](docs/COMBAT_DIVERSITY_3_0.md). New independent native-only CI captures actual F6 preparation, observed phases, time samples, result for 16 mechanical fights (8 routes × 2 layouts) and 3 unselected Kennels art comparisons, exact 1280×720 PNGs with actor/source/position/phase manifest and hashes. No simulated pose/phase, no new artwork or approval. Native capture CI pending, local Godot unavailable. First review native evidence, then original bone hound/handler concepts and D238 authored animations; preserve Battery/Orchard B and all Kennels alternatives. Verify pending 2.6/2.7 CI before promotion.

**Verified Ferry 2.5:** exact main 3a7cfcb [CI 47764879737](https://github.com/zampolit73/Misdeal/actions/runs/47764879737), 2227/2227, 120 natural fights/40 triples, 467 live F6 routes. A/B/C 40 wins each; human loss 1005.4/899.4/879.4; B/C 10 completed pulls each. C 10 attempts, 4 ordinary hits/34 HP, zero hits after confirmed live-to-live redirect. Partial behavior, pressure hypothesis not established; diagnostic only. [Actual cases](qa/combat_diversity_26/cases.json). Court green; broad smoke cancelled by later revision.


## Combat Diversity 2.7 — Armory sector QA (2026-12-07)

- Add isolated C with narrower 70° fixed sector, unchanged damage, warning and recovery; retain A/B.
- Add 108-case matched matrix with a spread-assault control and direct angle/HP boundary fixture. Runtime and balance pending; no campaign or art changes.


## Combat Diversity 2.6 — Kennels individual native-rest QA (2026-12-07)

- Add isolated C: each released hound gets at least 3s active native time before another special; partner remains eligible, existing geometry and damage retained.
- Add 120-case matched matrix and controlled rest test. Runtime/balance pending, no campaign or art changes.


**Verified Orchard 2.4 CI (2026-12-07):** [96 actual rows](qa/combat_diversity_25/cases.json), exact main 76a3023 [Combat Diversity 47763301527](https://github.com/zampolit73/Misdeal/actions/runs/47763301527), Court 47763301516 and broad smoke 47763301720 all green. 1385/1385, 32 triples, 466 F6. Wins A/B/C 32/32 each, human HP loss 845.3/803.1/788.7; redirects 0/6/6, paired focuses and genuinely redirected hits all zero. C fails natural follow-up pressure hypothesis; diagnostic only. Inherited Act II pressure still untested.


## Combat Diversity 2.5 — Ferry native guard follow-up QA (2026-12-07)

- Add isolated C with one ordinary guard attack attempt after successful landing, max 2.5s; preserve hook safety, native stats and previous A/B.
- Add 120-case matched comparison and controlled strike test; CI/runtime and balance pending.


## Combat Diversity 2.4 — Orchard reach-aware QA (2026-12-07)

- Add isolated mechanical A/B/C scenes on the exact selected Orchard art B. C estimates both attackers' native arrival/cooldown and allows up to six seconds of focus; preserve normal damage, rejoin and Knight protection.
- Add 96-case headless comparison and CI telemetry. Runtime verification and balance pending; no campaign or art changes.

## Combat Diversity 2.3 — Chapel cadence · 2026-12-07

- Add isolated C with 3s native rest after recovery rather than 0.45; preserve exact first series, previous A/B, no stat/media/campaign/save changes. Actual release and native displacement telemetry.
- 156 natural fights, 3489/3489, 52 matched triples incl late Act I; C all wins vs B51, lower total loss and fewer downed. 5s trial not selected due worse wounded group despite lower total loss; no native strike observed in either. 80 legacy rows exact, 463 F6, dedicated CI. Pressure/native/art/production gates open.

## Combat Diversity 2.2 — Last Battery mechanics · 2026-12-07

- Add ordinary A, exact original artillery B and crew-owned C on the exact selected B gallery under F6 `diversity23`. C holds crew during locked warning and impact, resumes native cooldown; no duplicate arrows, no new stats. Preserve old QA routes, campaign and approved art.
- 2784/2784, 168 natural fights/56 matched triples including actual late Act I builds; 10/10 first-bolt group spread improvements. C reduces total HP loss vs B but worsens Ranger solo Hunt, diagnostic only. 84 historical rows exact, 462 F6 routes, dedicated CI; difficulty/native/production gates open.

## Combat Diversity 2.1 — Weaver cooperative staging · 2026-12-07

- Add isolated C with reachable locked warning, native-speed physical cleaver staging, partner ownership/cleanup and actual post-catch native linked strike (max one). Original net slow, existing stats and A/B remain; no bonus hits or campaign/save/reward/media change.
- 132 natural fights/44 matched triples, 2216/2216 and original 64 rows exact; six real linked strikes vs zero B, all wins/lower C pressure; native/art/pressure and spread evidence open. F6 459, dedicated CI.

## Combat Diversity 2.0 — evidence triage and Caravan cadence · 2026-12-07

- Review all eight mechanics from 502 archived real rows; preserve separate art approval and production gates. Add reversible isolated C variant with 5s native-combat rest after original charge recovery, same stats and first path; A/B unchanged.
- 174 natural fights / 58 matched A/B/C triples including 18 authentic inherited profiles, 3198/3198; legacy 80 exact rows and 1464/1464 unchanged. All C wins, four bare Hunt defects resolved, wounded/inherited pressure still open. F6 458, dedicated CI; no campaign/save/reward/media change.

## Combat Diversity 1.10 — Chain Ferry · 2026-12-07

- Add isolated Act II F6 A/B with fixed catch corridor, 1.05s warning, one living opponent incl Jack, short continuous pull to marked radius-clamped landing, occupied-path cancellation and native ownership cleanup. Zero direct damage; no storm surge, campaign/save/reward changes; existing Water Gate and human stand-ins only.
- 80 actual fights / 40 A/B pairs, 1465/1465, 10 completed pulls, 23 misses and 6 interceptions. All wins, B lower HP loss, zero native guard hits on caught victim during pull or post-landing recovery; actual follow-up pressure and native/art gates open. F6 457, eighth mechanic QA pilot; dedicated CI.

## Combat Diversity 1.9 — Caravan Camp · 2026-12-07

- Add isolated F6 Act II A/B: real committed whole-floor sweep, 1.2s warning, 480/s actual movement, one existing-damage contact per opposing body including Jack, recovery and synchronous death/result cleanup. Existing living human stand-ins and temporary floor only; no final horse art, forced move, dismount or campaign/stat/save/reward change.
- 80 real fights / 40 matched pairs, 1464/1464; 260 contacts, 65 multi-body passes and 13 natural complete misses. Opposite initial side improves 15/16, one tie; B four solo Hunt defeats and higher HP loss, balance/cadence/native/art remain open. 455 F6 routes; dedicated CI.

## Combat Diversity 1.8 — Shattered Chapel · 2026-12-07

- Add actual isolated A/B F6 with alternating visible floor bands, 1.05s warning and three current-occupant strikes at 0.55s spacing. Recovery, held native source, death/result cancellation; no Last Rite, forced move, bonus ordinary hit or campaign/stat/media change.
- 80 natural fights / 40 matched pairs, 1464/1464, 274 pulses and 275 contacts (115 empty, 82 multi); first-cycle shadow opening lower damage in all 16 paired B cases. All wins and B greater human damage; balance, native and original role/arena/card art remain open. 453 F6 routes; dedicated CI.

## Combat Diversity 1.7 — Guard Kennels arena alternatives · 2026-12-07

- Add three exact recovered original static fortress kennel backgrounds and lossless source masters, isolated F6 `diversity17` with same real 1.6 B mechanics and original crypt baseline retained. No inherited living mask. B courtyard recommended, no owner approval; enemy sprites still placeholders.
- Actual headless Godot 4.7.2 235/235, 16 natural fights on both layouts and two real plans, 12 exact mechanical matches with miss/interception; 451 QA routes. Native art/role/card/balance review remains open; no campaign/save/reward or production change. Dedicated CI gate.


## Combat Diversity 1.6 — Guard Kennels · 2026-12-06

- Add isolated Act I F6 A/B with identical two bone-raider stand-ins and bailiff handler, two formations and actual plans. B sequential fixed warning/360-unit/s swept lunge; first actual live opposing body takes one ordinary attack including Jack; misses, recovery, source/handler/marked-death cancellation. No Shepherd rush or global AI/HP/damage modifications.
- 80 real battles (40 matched pairs), 1461/1461, 34 special native strikes, 9 real intercepts and one natural miss, 448 F6 routes. All win, lower B human HP loss; pressure, native, new hound/handler and arena/card art remain open. Earlier tuning superseded, no campaign/F5/save/reward change; dedicated CI.

## Combat Diversity 1.5 · B selection — 2026-12-06

- Owner selected exact B cider press yard. Mark selected F6 scene and battle/result labels, preserve A/C, original temporary control and all exact assets. No combat, campaign or save changes. Selection-only local rerun: 110/110, 8 fights, 6 exact matches and 446 F6 routes. Original 1.5 main c18dc9b5 development rights inventory 782/782, 0 errors (run 47693074821); release blocked by the same 10 findings. Gaming CI in progress at selection. Native review and balance remain open.

## Combat Diversity 1.5 — Abandoned Apple Orchard art · 2026-12-06

- Three original unselected arena candidates (A old orchard, B cider press yard, C breached wall), lossless source/runtime receipts and registered hashes. F6 `diversity15` matched against original temporary B control; no inherited living masks.
- Eight actual battles, 110/110, six exact mechanical matches, F6 446 routes; dedicated CI audit. Prior 1.4 Combat Diversity, Godot smoke and Court F6 CI green. Native, choice, balance, role/card art and distribution remain open; no campaign/F5 or gameplay change.

## Combat Diversity 1.4 — Abandoned Apple Orchard · 2026-12-06

- Add isolated Act II F6 A/B encounter with three same-act live stand-ins, opposing visible flanks, two mirrored formations, real central deployment markers/drag bounds. B warns and coordinates normal targets on isolated ranged companions, rejoin/source death/interception release; no bonus attack or stats, no solo/solo+Jack penalty.
- 939/939 local, 64 natural fights across 32 matched pairs, 16 solo/solo+Jack exact matches, six actual redirects and four ordinary marked hits but no natural redirected or paired hit. All wins, balance/pressure open; two rejected earlier configurations documented. Prior 148/148, F6 443; extend dedicated CI. No production, approved art or save changes.

## Combat Diversity 1.3 · B selection — 2026-12-06

- Owner selected B Artillery Gallery; mark exact selected QA scene and result, preserve A/C, original temporary baseline and all lossless assets. No combat or campaign changes.
- Confirm original 1.3 main Combat Diversity, Godot smoke and Court/F6 CI successes. Development license inventory 775/775, zero errors; strict distribution remains blocked by ten previously documented findings. Native and balance review still open.

## Combat Diversity 1.3 — Last Battery arena art · 2026-12-06

- Three original unselected QA plates, normalized lossless runtime exports plus preserved source masters and exact prompts/hash registry. F6 `diversity13` contains A/B/C and unchanged temporary baseline; same two formations, actual ballista planner and hazard, remove inherited masks in candidates.
- Eight real fights, 84/84, six exact mechanical matches, prior 148/148, F6 441; dedicated CI audit. No final art selection, new card/role art, native/human or balance acceptance; no campaign/F5/approved asset changes.

## Combat Diversity 1.2 — Cursed Armory · 2026-12-06

- Add F6-only A/B encounter with same roster, two formations and real tactical planner. B replaces armor's ordinary strike with locked 110° clipped floor sector, true occupant damage, 1.1 s warning and 1.6 s recovery vulnerability; previous state restored on cancel/death/finish/exit. Geometric QA cues and existing Act I placeholder art only.
- Run 24 matched pairs including three solos, duo, trio and real Jack state; 639/639 local checks, 36 resolved sweeps, 40 actual occupants, four multi-target strikes, actual recovery damage, zero regular B hits. All wins; tactical opener/balance and native art review remain open. Old 148/148, F6 438, dedicated CI extended. No production changes.

## Combat Diversity 1.1 — matched net–cleaver experiment · 2026-12-06

- Add isolated F6 A/B comparison for Weaver’s Yard; actual caught-unit pursuit using ordinary movement, attack range/cooldown/damage; temporary speed restoration and actual link/hit telemetry. Two additional screened deployments per variant; no production stat changes.
- Add 32 matched pairs spanning recorded inherited HP/builds (including Jack), two actual plans and four enemy formations. Controlled boundary and natural battle evidence separated; 963/963 local, prior pilots 148/148, 436 F6 routes. All wins and no natural linked strike; pressure gate remains open. Reject/revert earlier/longer net timing; persist results and dedicated CI gate. No final art or campaign promotion.

## Combat Diversity 1.0 — isolated encounter pilots · 2026-12-06

- Design eight potential encounters, four per act, preserving 12+XIII and current bosses.
- Two QA-only real planner battles with two formations, warning→lock→resolve/cancel line and temporary net movement penalty, exact speed restoration and honest hit/miss HUD. Existing same-act art temporarily reused; no new final sprites or arena art.
- Local 148/148, twelve natural battles; 435 F6 entries. Net pressure not yet established. Dedicated CI pending. Production registry, save schema, F5 and approved assets unchanged.

## Demo readiness 14.4 — actual F5 quit and minimal loader diagnostic · 2026-12-06

- Verify 14.3 raw CI, independently replay all 14 packed gates from 47-member original artifact, strict Forge/Relic/Ritual clean; retain four outstanding shutdown groups.
- Actual menu/pause Save Exit and relaunch in separate processes, two independent headless 37/37 checks; three Main/Continue cycles release old scenes and plateau; WAV shutdown finding remains open.
- Reproduce resource-loader teardown outside Misdeal with tiny script preloads, direct/background controls and repeated cases; actual Travel dependency probes and 24-load counters preserved. No synchronous production bypass or audio/media changes.
- Add matched headless/native graphical diagnostic workflow, 27/27 local harness cases functional (10 OPEN), six parser and 14 raw export tests pass; native evidence pending, no release clearance.

## Demo readiness 14.3 — shutdown triage and strict gates · 2026-12-06

- Verify 14.2 raw CI and actual 47-member evidence, including all five live V5 families and real receipt.
- Isolate Forge QA catalog reference retention and variable OGG teardown; local catalog lookup and bounded real wall drain. All three exact revised fixtures clean in 12/12 source/mounted runs; retain functional counts. Strict clean gate fails while preserving diagnostics; 14 helper tests pass.
- Settle the actual last Blood Ledger Table deal; source/mounted 4/4, no observed audio resource errors, 10/11 objects still OPEN. Real I/II and standalone threaded scene resource load show RefCounted rc0 warnings with stable counts after first load, zero orphan nodes; direct clean. Preserve production asynchronous transitions; no native/release claim.

## Demo readiness 14.2 — live Travel V5 regression gate · 2026-12-06

- Reproduce eight stale assertions against actual approved runtime; update Merchant timed reveal and Forge/Relic renderer isolation plus explicit legacy V4 checks, no game or art change.
- Actual source and mounted E checks: Merchant 1879/1879, Forge 236/236; all five live families 6746/6746 over 293 contexts, real Blood Ledger 4/4 at natural clock. Preserve observed terminal leaks as OPEN, record invalid accelerated driver attempt.
- Add complete normal V5 and actual receipt gates to internal export CI, strict exact markers and post-terminal diagnostics; 13 helper tests pass. 14.1 raw CI success, 35-member artifact digest/CRC/runtime verified; prior Smart QA and new CI pending, release blocked.

## Demo readiness 14.1 — measured Travel authoring trim · 2026-12-06

- Verify prior 14.0 paired export and Smart QA CI, original 31-member artifact digest/CRC and runtime gates.
- Add E profile D→E: 926.6 → 877.5 MB, −49.1 MB, 5802 retained members exact SHA, 1875 UID bindings and 27 class records unchanged. Only reviewed eight Batch 02 offline source namespaces omitted; live Pilot 01/Batch 03 masters and all source files in Git retained.
- D/E actual F6 3292/3292 (217 contexts), E original assets 956/956, text 377/377, OGG 15/15, Final Five 59/59, Travel II 7588/7588, natural I 4/4 and II 126/126. Supplemental V5 merchant seven/forge one identical assertion failures; road/relic/ritual functional pass. Record shutdown diagnostics OPEN; eleven tests pass; new CI pending. No runtime/media/rights change or release.

## Demo readiness 14.0 — measured offline-source trim · 2026-12-06

- Verify failed 13.9 CI artifact and successful Smart QA; exact post-terminal resource warning format misclassified. Add strict terminal log parser preserving OPEN teardown findings, with genuine unexpected errors fatal.
- Measure actual original/import pairing and SHA-identical ZIP members; prove narrow Final Five authoring namespace omission, C→D saves 179.5 MB (16.23%), retains 5836 common SHA-exact members plus semantically validated UID/class caches. Retain all original inputs in Git.
- Mounted D 967/967 raw, 378/378 text, 15/15 OGG, actual Final Five 59/59, Travel II 7588/7588, Ranger I four natural victories and saved II 126/126 to City. Add paired internal CI and eight unit tests. No source media/gameplay/approval/license change, no release package.

## Demo readiness 13.9 — packed raw-media recovery · 2026-12-06

- Verify actual prior CI artifact and Smart QA. Retain exact tracked media through a temporary manifest-driven export plugin: 1007 original binary files, 380 text files; CRC and isolated FileAccess SHA pass. Restore 15 original OGG after the image-only campaign exposed four missing raw audio paths. Candidate C 1.106 GB / 5,960 entries, 9.3% smaller than A, not minimal.
- Actual isolated packed Travel II 7588/7588, 63 cases; real Ranger I victory 4/4, same saved II campaign 126/126 to City, no final raw-media errors; retain engine teardown warnings. Add internal reproducible text-evidence-only CI; no active player preset, distribution, runtime/asset change or rights clearance.

## Demo readiness 13.8 — actual export footprint · 2026-12-06

- Independently verify full-history DEV 768/768, zero errors; strict release still fails all ten unresolved items. Retain original archive hashes and findings.
- Actual Godot 4.7.2 two data ZIPs: 1.220 GB / 6,451 members → 0.667 GB / 4,953, minus 45.3%; exclude four source/dev groups, restore 380/380 exact raw text files. Mounted original/candidate probes confirm three raw source-image gaps remain; small isolated engine add_file experiment proves possible byte-preserving solution. Add reproducible diagnostic-only workflow and six analyzer tests; CI pending, no executable, no runtime/asset/approval or rights-status change.

## Campaign 13.6 verified / development inventory 13.7 · 2026-12-06

- Verify actual native campaign three jobs, 201/201 + 378/378, all ZIP and 81 manifest entries, actual 66 stills and 4,539 movie frames; same-input 374 decision/state rows/side and battle seconds exact. Retain all genuine defeats; separate observer timing. Smart QA selected visual: GUT 482/482, hub 1534/1534.
- Register exact original bytes and documented project-source evidence of nine retained native QA crops and one Faceless Card QA shader: 768/768 current relevant paths, 116 batches. Full-history development/strict rights gate pending; all unresolved legacy rights remain open. No runtime, asset, balance or VFX changes.

## QA catalog 13.5 verified / campaign replay diagnostic 13.6 · 2026-12-06

- Verify selected Smart QA on `2d3f38b`: 482/482 GUT, 1534/1534 QA Hub, 46 canonical cards, 29 Travel, 2 fixed Court replays. Focused 58/58, both archive digests and relevant original logs independently checked. No skipped release/campaign claim.
- Refresh the existing real three-roster F5 campaign workflow; record each first configured Act I seed twice in distinct clean profiles, compare actual decision/state and observer timing, retain valid defeats and never substitute a repeated outcome as winning source. Add 7 comparator tests and explicit boss-plan log metadata. Native refresh pending; no player runtime changes.

## Court seal 13.4 verified / QA catalog counting fix 13.5 · 2026-12-06

- Verify isolated two native A/B pairs (2,628 frames, 9,692 normalized rows/side, 7,092 poses, exact cue/PCM), 472 original overlaps vs zero compact, both strict cases unchanged, 27 actual F6 A/B checks. Exact retained 13.2 trace and PCM match. Save digest ledger and unscaled real frame crop comparison; no live VFX change or approval.
- Main 13.3 focused replay 58/58 verified. Broad QA failed 1482/1483 because two fixed Court replays were counted as authored cards (48 vs 46). Correct route and GUT checks to require exact canonical registry keys and independently require both fixed real routes/preparation; expand focused trigger for tests. Main QA rerun pending. No runtime change.

## Court fixed F6 replay 13.3 · QA-only integration · 2026-12-06

- Verify original 58-check actual F6 smoke, positive two strict live-to-live redirects and negative zero, both wins, exact placement/plans, F9/F10 and ordinary options restored. Archive evidence digest. Integrate five identical tested QA scripts, mark focused CI on relevant main paths, and document `court133` search. No production gameplay or VFX changes; main QA rerun pending.

## Court 13.2 native verified / F6 Court 13.3 · QA checkpoint · 2026-12-06

- Verify both native 13.2 fights, 1,314 frames, 1,182 post-draw observations, two strict actual redirects at draw f255/process f256, negative control zero, all 28 manifest entries and 16 PNGs. Both natural victories; existing live seal still intersects HP bar. Persist evidence ledger; no new VFX.
- Main 13.0 default native gate 23/23 and clock 2/2 green. Smart QA cancelled after successful core steps by newer docs-only main commit; retain incomplete status.
- Stage two searchable fixed QA Hub Court fixtures with exact real legal plans and positions, visible fixed options and normal settings restoration, F9/F10 and actual start button. Headless actual hub test pending; no live mechanic, VFX or player-profile change.

## Court redirect 13.1 verified / 13.2 native replay · QA checkpoint · 2026-12-06

- Independently verify all eight headless artifact digests, 80 manifest entries and reports: 32 natural wins, 19,794 sampled snapshots, 48 strict living-target redirects across 24 positive cases, eight negative controls. Both live Bailiffs switch from Mage/Ranger to marked Knight at warning→active f256 without forced gameplay. Persist full ledger; actual native visual confirmation still pending.
- Stage real native seed-713 positive and negative fixture replays, explicit 60Hz fixed recording clock, original legal preparation, actual draw telemetry, decoded screenshots and stereo mixer. No main mechanic or VFX modification.

## QA Recording Audio Clock 13.0 verified and integrated / Court redirect 13.1 · QA checkpoint · 2026-12-06

- Verify both native clock jobs, six recordings (5,613 real frames), 42 manifest entries, exact independent comparator replay. Fixed A/A exact all cue rows and stereo WAV despite 220ms stalls, with matched gameplay and cue requests across wall/fixed modes. Court wall/fixed WAV difference retained; no general cross-clock equivalence.
- Integrate guarded explicit recorder-only 60Hz API, optional `fixed` natural recorder argument, guard/stress harness and comparator from the exact verified revision. Main relevant-path clock CI enabled; ordinary live wall clock, palette, mechanics and approved VFX unchanged. Main native/Smart QA reruns pending.
- Stage separate 32-case real legal Court redirect search (front defense/rear Knight assault or hunt) with strict live-to-live redirect criterion and full negative evidence. Headless search pending; no production combat or VFX change.


## Combat Audio Clock 12.9 verified / QA Recording Audio Clock 13.0 · QA checkpoint · 2026-12-06

- Verify eight real native recordings, 8,316 frames, retained trace and identical cue requests. Real same-frame wall stress changes a throttle disposition per fixture and cascades into 162 cue row differences; fixed A/A exact cue rows and PCM under same delay. Persist actual results and artifact digests. No claim of a live F5 defect.
- Stage guarded optional 60Hz native recorder clock on main-based separate QA branch, explicit `fixed` argument, legacy default and rejected late/incorrect/non-recording config. Native standard Court/Firepot A/A + legacy controls pending; no main runtime or asset change.

## Enemy Review 12.8 verified / Combat Audio Clock 12.9 · QA checkpoint · 2026-12-06

- Verify all five integrated jobs, 117 F6 checks, four paired native captures (8,374 frames; 54,762 original normalized rows per side), exact paired cue rows/PCM and all three VFX gates. Persist all ZIP/manifest digests and independently reproduced results. Two Court PCM tracks match 12.6 originals rather than 12.7; preserve known cross-run discrepancy, not a VFX regression.
- Stage two native same-fixture four-mode clock experiments with real mixer gate diagnostics, one controlled same-frame 220ms stall, optional fixed 60Hz QA-only capture clock, exact retained gameplay/cues/PCM gates. Local isolated clock behavior verified; native CI pending. No production change.

## Court Seal 12.7 verified A/B / Enemy Review 12.8 · QA checkpoint · 2026-12-05

- Verify four native pairs, 7,802 frames, 62,730 normalized original rows per side; eliminate 1,210 baseline seal-body overlap frames (zero candidate), preserve 1,220 seal draws and exact phase/owner/cleanup. Exact paired PCM and cue rows; cross-revision 12.6/12.7 PCM differs with five throttle disposition changes, retained audio expectation unmet. Persist evidence and native crops; keep QA-only.
- Stage combined isolated F6 A/B branch with four fixed real fixtures, legal plans, real wave-II prep, F9 replay and F10 return, ordinary routes opt-out. Four native pair regressions and headless real hub smoke pending. No main runtime/asset change.

## Court Verdict 12.6 verified / Court Seal 12.7 · QA checkpoint · 2026-12-05

- Verify eight native runs (7,326 frames, eight natural wins), two warning and two actual active interruptions; staggered Hunt f740 clears both living affected Bailiffs' targets as well as phase and mark. Zero strict redirects remains an explicit coverage gap. Persist full evidence and native crop review.
- Stage compact 16px Court seal in reserved marked-HP readout lane, preserving warning/active state and warning tether, four paired native same-fixture checks for retained trace/PCM, actual draw and rect safety. Isolated smoke and synthetic diagnostic passed; native jobs pending. No live gameplay, visuals, assets or sound change.

## Firepot Area 12.5 verified / Court Verdict 12.6 · QA checkpoint · 2026-12-05

- Verify all three native Firepot A/B pairs: 4,336 movie frames, 19,276 original normalized rows per side, exact retained 12.3 gameplay/pose trace and PCM; four real 72px boundaries with 19 frames each and clean expiry. Persist native crops and verification. Candidate stays QA-only.
- Stage eight legal Court natural scenarios to target strict actual Bailiff redirect and death in active verdict. Add real affected IDs and lethal-hit/target-switch evidence gate; no runtime/gameplay/visual change. Native jobs in progress.

## Shepherd Rush 12.4 verified / Firepot Area 12.5 · QA checkpoint · 2026-12-05

- Verify three native A/B pairs, 7,704 frames, 40,999 identical retained normalized original rows per side, exact PCM and 234 correct boost/depth samples. Persist 1:1 native crop comparisons: foreground actor occlusion corrected and expiry/death cleanup retained. Keep QA-only.
- Stage Firepot existing-contact fixed-radius ground-layer contour in separate QA branch; isolated Godot geometry and cleanup smoke passes. Three real paired native runs in progress, with retained gameplay/pose/PCM and actual boundary timing gate. No production code, gameplay, asset or audio change.

## Enemy Special 12.3 verified / Shepherd Rush 12.4 · QA checkpoint · 2026-12-05

- Six natural native tests verified; three genuine multi-victim Firepot contacts, one warning-phase Scribe interruption, zero actual Bailiff redirects/active-phase interruptions. Persist native crops and exact damage/phase evidence. Stage depth-sorted local floor notches instead of the prior QA overlay with same marker geometry and eligibility, strict paired trace/PCM and z-depth gate; native results pending. No production change.

## Shepherd Rush 12.2 verified / Enemy Special 12.3 · QA checkpoint · 2026-12-05

- Verify all three native paired archives: 40,999 identical normalized original rows per side, 7,704 movie frames, exact PCM, 234 true mark samples. Native stills confirm onset and cleanup; identify overlap with foreground lamb in close formation. Keep visual candidate isolated awaiting refinement/approval. Stage six new lawful natural Firepot/Court trigger-coverage routes; new native jobs in progress. No production gameplay, visuals, audio or asset changes.

## Enemy Special 12.1 complete / Shepherd Rush 12.2 · isolated QA · 2026-12-05

- Seven native routes green, archive/manifest hashes verified, 7,309 frames. Shepherd actual warning/rush (3/3) and living expiry (2/3) established; Court and Firepot missing trigger coverage recorded explicitly. Stage opt-in active lamb marker with retained-trace, real marker eligibility, native duration and PCM A/B gate on separate QA branch. Correct frame-count gate type; successor native pairs in progress. No main gameplay, VFX or asset change.

## Enemy Special 12.1 · isolated QA checkpoint · 2026-12-05

- 12.0 integrated 23/23 native and Smart QA green. Stage seven targeted natural special tests on isolated QA branch; legal pre-fight/wave-II positions and real plans, precise target/phase/damage identity telemetry. No main runtime or asset changes; results pending.

## Enemy Motion 12.0 · live promotion · 2026-12-05

- Three road roles settle extended stopped walk pose to original IDLE0 after .05s stationary: crossbow, shield and Firepot. Five native pairs verified, 42 corrected display samples, 27,111 identical gameplay rows, five identical PCM tracks. Preserve logical walk clock/hysteresis, RNG, actual prep/contact/recovery, audio and art. Add exact five-route stop regression within all 23 existing native routes. Integrated CI pending.

## Enemy Motion 12.0 · QA checkpoint · 2026-12-05

- Inspect five native stop sequences and stage an opt-in three-role stance settle after .05s confirmed stationary movement. 52 existing frozen WALK samples, 42 expected corrections. Keep existing frame clock, logical hysteresis, RNG, combat and audio unchanged; five paired tests pending. No main runtime change.

## Enemy Animation 11.4 · Medic live · 2026-12-05

- Promote Medic after original strict paired retry succeeds, including equal PCM. Five display-only changes, 4,534 identical gameplay rows and six crop samples. Extend permanent native gate; 21 grounded recovery roles, 35 attack contact maps retained. No audio, art, gameplay or timing changes. Integration pending.

## Enemy Animation 11.3 · live partial promotion · 2026-12-05

- Enable twelve evidence-backed late-hit transitions, including exact Warden live guard. Ten pairs accepted, 155 corrected states, 51,932 exact gameplay rows, ten equal PCM tracks. Add permanent ten-route gates; Medic withheld after audio mismatch and retry requested. Twenty roles live, main integration pending. No gameplay, assets, sound or timing changes.

## Enemy Animation 11.3 · QA checkpoint · 2026-12-05

- Audit 16 previously integrated native route archives, verify hashes and inspect 39 native-scale crops. Stage late-hit recovery for 13 evidenced roles, including exact Warden renderer guard; 157 moving HIT2 samples. Eleven native paired tests pending, no main runtime changes.

## Enemy Animation 11.2 · live promotion · 2026-12-05

- Promote crossbow grounded hit recovery using its exact approved renderer guard; two native pairs, ten corrected forward samples, 9,438 identical gameplay rows and two identical PCM tracks. Extend existing permanent gates. Eight recovery roles live; integration pending. No mechanics, art, sound or timing changes.

## Enemy Animation 11.1 · partial live promotion · 2026-12-05

- Enable existing late-hit recovery for four native-reviewed Act II roles; 32 forward transitions and three latched samples, 15,248 identical gameplay rows and four equal PCM tracks. Add exact counts and no replay checks to existing Act II gates. Crossbow kept isolated after guard mismatch; Banner import crashed. No gameplay/art/audio changes. Integration pending.

## Enemy Animation 11.1 · QA checkpoint · 2026-12-05

- Verify nine natural special coverage captures and archive hashes; record actual Scout intercept, Crossing push/reset, master-death unlink and Court rest-phase stop. Stage five individually evidenced late-hit recovery roles on an isolated branch; 42 forward samples retained HIT2. Six native pairs pending; no runtime edits on main.

## Enemy Animation 11.0 · QA checkpoint · 2026-12-05

- Verify integrated 10.3 native 23/23 and Smart QA success. Stage nine isolated ordinary F6 special-trigger coverage cases using existing defense/assault and hunt/assigned-target plans, with native AV and controller/actor telemetry. No main gameplay, art, sound or balance edits. Native results pending.

## Enemy Animation 10.3 · live promotion · 2026-12-05

- Promote five individually native-reviewed Act II source contact mappings, 11/11 attacks, 27,169 matching gameplay rows and seven identical PCM pairs. Extend permanent native regression to 23 routes; no art, balance, mechanics or audio changes. Integration and special-ability coverage pending.

## Enemy Animation 10.3 · QA checkpoint · 2026-12-05

- Confirm integrated 10.1 main 16/16 native and Smart QA. Verify seven native Act II baseline archives and 11 ordinary unsynchronized strikes across the final five roles. Stage five individually source-reviewed contact/recovery rows and seven strict paired comparisons including actual road mechanics and target selection. Main documentation only; no runtime, balance, art or sound changes.

## Enemy Animation 10.1 · live promotion and 10.2 QA · 2026-12-05

- Promote ten individually native-reviewed ordinary Act I enemy contact/recovery mappings. 17/17 strikes, 17,158 exact gameplay rows, 496 target-only presentation changes, three identical mixer PCM pairs. Retain all previous routes and add three permanent native regressions (16 total). No mechanics, art or audio changes.
- Stage seven genuine Act II F6 coverage routes for the final five uncorrected contact roles, including scout objective, trap, banner, firepot wave/splash and cutthroat targeting; all seven headless route probes passed, native evidence pending.

## Enemy Animation 10.1 · QA checkpoint · 2026-12-05

- Verify 9.9 integrated thirteen native jobs and three additional natural Act I baseline routes. Observe 17 unsynchronized contacts across ten roles. Stage individually selected existing-source mappings and exact gameplay/transform/controller/PCM comparison on isolated QA branch; no main runtime, art, rules or audio change.

## Enemy Animation 9.9 · live promotion · 2026-12-05

- Promote native-reviewed Homunculus source attack contact (3/3 natural strikes), preserve 4,920 gameplay rows, original PCM and laboratory hazard counters. Add a thirteenth natural regression, including no post-contact preparation replay. No art, stats, rules or audio changed. Integrated native confirmation pending.

## Enemy Animation 9.9 · QA checkpoint · 2026-12-05

- Confirm integrated 9.8 B Smart QA and all twelve native jobs green. Stage a Homunculus-only source contact mapping in isolated paired solo Lab QA; require three natural strike contacts and exact state/PCM and laboratory counters before promotion. Main documentation only; no runtime or art changes.

## Enemy Animation 9.8 B · live promotion · 2026-12-05

- Promote native-reviewed forward late-HIT recovery for Skeleton, Bone Thrall and Road Cleaver with exact source/ordinary renderer guard. Seven A recoil replays eliminated; 35 display samples improved, 17,705 ordered gameplay records and three PCM identical. Maintain all twelve native regressions and enforce continuity gate. No art, mechanics, sound or balance changes. Independent solo coverage confirms three Homunculus unsynchronized strikes; candidate next.

## Enemy Animation 9.8 · QA checkpoint · 2026-12-05

- Verify 9.7 main 12/12 native and Smart QA; reject late-HIT A after seven expiry-tick recoil replays. Stage B on current main with an explicit no-replay gate and stable visual recovery; paired native pending. Stage three independent natural solo captures for missing special-controller coverage. Documentation only on main, no runtime or art changes.

## Special enemy contact timing · 9.7 · live promotion · 2026-12-05

- Promote six native-reviewed ordinary strike mappings including solo-tested Medic; retain missing Homunculus attack as unresolved. Seven contacts and 18,184 exact paired rows; special controller counters and PCM unchanged. Expand main native regression to twelve routes; separate late-HIT movement QA experiment remains isolated.

## Special enemy contact timing · 9.7 · QA only · 2026-12-05

- Verify eight live native routes after 9.6. Stage six authored creature/caster contact sequences and solo medic natural retry with actual special-controller trace equality. Preserve mechanics, art, gait, audio and eight-route main regression; candidate native review pending.

## Enemy animation 9.6 · five-role promotion · 2026-12-05

- Promote five source-specific attack mappings after seven verified real attacks and unchanged gameplay/PCM in four paired routes. Keep field medic mapping out of live until natural weapon coverage. Expand native regression to eight routes; no changes to art, stats, support or audio.

## Enemy animation heavy/support batch · 9.6 · QA only · 2026-12-05

- Verify previous live ordinary enemy contact rollout; stage six source-specific attack mappings and paired native five-encounter comparison including genuine healing and lifecycle coverage. No changes to main, art, balance or actual support mechanics. Native comparison pending.

## Ordinary enemy contact timing · 9.5 · 2026-12-04

- Promote native-compared authored contact and recovery timing for five ordinary enemy packs. Ten strikes and exact 19,388-row gameplay comparison passed; preserve balance, assets and audio. Ordinary renderer activation verification pending.

## Ordinary enemy animation 9.5 · QA only · 2026-12-04

- Confirm ten contact-pose lags in five ordinary enemy source packs; stage role-specific anticipation/contact/recovery candidate in QA. Preserve approved art, mechanics, timings and optional F6 renderer. Native review pending.

## Demo Readiness 10.0 · 2026-12-04

- Extend existing three-roster campaign gate with native video and stereo PCM, retain previous actual route and save checks. Add independent full-history distribution rights preflight and human acceptance checklist. Corrected Jack diagnostic green; no runtime changes. New campaign and license CI pending; public release not cleared.

## Boss contact production activation · 2026-12-04

- Promote exact no-metadata native-tested boss renderer after four successful routes and 28,532 identical gameplay rows. Preserve audio and balance, note Warden capture throttle variability. Integrated main CI pending.

## Boss contact native evidence · Animation & Audio 9.3 · QA only · 2026-12-04

- Verify all 16 boss contact poses and both natural phases, exact gameplay trace equality. Stage ordinary renderer activation without metadata and restore full four-route regression. Document Warden wall-clock mixer variability and Jack crowd occlusion separately. Main unchanged; no-metadata native verification pending.

## Boss contact timing · Animation & Audio 9.3 · QA only · 2026-12-04

- Stage exact-source Warden staff and Gart axe contact timing with natural pre/post-phase QA. Preserve live Knight/Jack/crossbow, optional melee F6, mechanics, assets and audio; native comparison pending.

## Jack and crossbow contact timing · Animation & Audio 9.2 · 2026-12-04

- Promote native-compared source-specific bite/release poses to ordinary battles; 14/14 target events, exact gameplay trace and PCM comparison. Preserve optional F6 and fallback. Restore four-route native main regression; no-metadata activation verification pending.

## Jack/crossbow contact timing · QA only · 2026-12-04

- Verify Knight production activation on all four actual native battles. Stage separate Jack and crossbow contact/recovery timings in QA only; original gameplay, art and audio unchanged, native candidate review pending.

## Knight contact timing · Animation & Audio 9.1 · 2026-12-04

- Promote native-compared D412 sword contact ordering in ordinary battles; no damage/cadence/position/audio changes in paired evidence. Preserve prior optional melee F6 and fallback art. Correct Gart capture mode; production activation verified by pending four-route native rerun.

## Natural combat contact candidate · QA only · 2026-12-04

- Four native baseline captures succeeded; confirmed Knight damage-before-sword contact and incorrect shared ranged disable in Gart QA. Stage approved D412 contact cels 3/4 and recovery in opt-in QA candidate, correct capture mode; live behavior unchanged. Native comparison pending.

## Natural animation and audio evidence · QA branch · 2026-12-04

- Add isolated full-rate 60fps native combat recording with actual stereo mixer and event/pose telemetry for four representative I/II fixtures. No forced damage or victory, no runtime changes. Native validation pending.

## Faceless Card D promotion · 2026-12-04

- Promote exact native-reviewed local-cloth composition. All 15 outcomes × five sample times inspected, 285 unrelated frames byte-identical, 72/72 native routes. Original sources, rewards, mechanics and timings unchanged. Full-rate motion/audio and human F5 remain separate. [Native evidence](docs/TRAVEL_BATCH03_REVIEW.md).

## Faceless Card local-cloth candidate D · 2026-12-04

- C native gate passed; 285 other frames byte-identical, 16 exact source files verified. Reject remaining warm candle-side cloth patch. Stage D source-local fold reconstruction and tighter coverage; inspected all 15 offline composites, original prop masks and gameplay retained. Native D acceptance pending.

## Faceless Card A/B visual rejection · 2026-12-04

- Main Smart QA green. Reject B despite technical success: dark card edge, rim sampling and bribe_scar clipping. Stage C with source-alpha-based detached reward mask, tight card core, interior-only cloth sampling; preserve art/geometry and outcomes. Original paired evidence retained. C native review pending; no main changes.

## Faceless Card seam · QA candidate · 2026-12-04

- Integrated Batch 03 native focused gate passed, verified 360 original frames. Confirmed legacy cloth overlay seam in V5. Stage a reversible local composite in QA only; preserve card/reward sources and game state. Native comparison pending. [Evidence](docs/TRAVEL_BATCH03_REVIEW.md).

## Jack approach promotion and Travel CI isolation · 2026-12-04

- Promote the exact native-verified Jack renderer and regression from `d3a6db92`/`cbb17e8` to main; no new renderer edits, approved art, game rules, camera, interaction, audio or save changes. [Native A/B 47312968592](https://github.com/zampolit73/Misdeal/actions/runs/47312968592) passed, original archive and 416 hashes verified; sampled native frames demonstrate the specific crossing correction. Full-rate playback/audio and human F5 remain open; integrated full and focused CI are pending.
- On baseline `8391428`, [Smart QA 47310996432](https://github.com/zampolit73/Misdeal/actions/runs/47310996432) completed steps 1–32 successfully, including GUT 481/481 and native Batch 02 31/31. Batch 03 printed its full 72/72, 288 V4, 576 V5, 360-frame pass marker at 10:25:21Z; the job was canceled immediately afterward at the 30-minute limit (runner start 09:55:10Z), before the independent file count/hash/upload step completed. Overall status canceled, not green; combined archive 1,063,727,413 bytes exceeds connector download limit. Batch 03 exit warnings: 305 ObjectDB instances and one resource still in use, separate cleanup follow-up. Extend main job budget to 45 minutes without relaxing individual timeouts or assertions; share the exact Batch 03 native gate with a path-scoped independent workflow so its evidence is available without waiting for the full release matrix.

## Jack group approach · QA candidate · 2026-12-04

- Separate companion road lanes on approach to the shelter instead of overtaking through Ranger. Preserve all approved art, absolute stature, scene duration, interaction and outcome; exact post-arrival feet/camera verified in matched logic-only runs. Candidate remains isolated on `qa/jack-entry-staging`. Native A/B 47312968592 passed; 398 original stills, 14 lossless keyframes, two silent 30fps videos, 416 hashes verified. Sampled native frame review confirms separated entry silhouettes; original post-arrival positions and 175 gold match. Well/Altar offline pose review found no clear contact issue; preserve assets. Main promotion still pending baseline Smart QA; no main release or full-rate/audio/human acceptance claim. [Evidence](docs/TRAVEL_BATCH03_REVIEW.md#jack-group-approach--qa-candidate).

## Travel native gate checkpoint · 2026-12-04

- On `4f31303`, [Smart QA 47305789229](https://github.com/zampolit73/Misdeal/actions/runs/47305789229) passed steps 1–31, all step 32 drivers through Pilot Batch 01 (11/11), and the independently executed Batch 03 step 33. Only step 32 Batch 02 failed: GDScript could not infer `waiting` from a dynamic Node2D property. Batch 03 passed 72/72 real V5 routes, 288 separate V4 and 576 V5 samples, 98/98 provenance and the exact 360 actual 1280×720 JPG frame gate. Overall CI remains red. Explicitly type the Batch 02 bridge predicate as bool; provide the same strictly headless-only draw-completion signal as Batch 03, skipping only image I/O in headless, with distinct pass markers. Retain all 31 actual route, economy, repeated input, save/reload, pause/skip/natural finish and separate V4/live V5 bridge assertions. Native requires all 93 original 1280×720 PNGs plus its contact sheet. Godot 4.7.2 local import and 31/31 logic-only replay passed (exit 0, no script/parse/assertion failures; teardown 12 ObjectDB and one resource still in use); 279/279 Batch 02 asset hashes and 21/21 selector tests. Native Batch 02 rerun pending.
- The [combined native evidence](https://github.com/zampolit73/Misdeal/actions/runs/47305789229/artifacts/15827547709) ZIP is 925,085,916 bytes, above the connector’s 512 MiB download limit; the original pixels have not been reviewed in this session. Keep the combined artifact and additionally upload only the Batch 03 directory with the exact frame count, native log and SHA-256 manifest. This is evidence access, not a relaxed gate. Native still review (Well, Jack, Altar, Faceless Card first), full-rate motion/audio and human F5 remain separate. No production code, artwork or gameplay changes. [Details](docs/TRAVEL_BATCH03_REVIEW.md).

## Release Travel gate follow-up · 2026-12-04

- On `6a0ae29`, [Smart QA 47268946578](https://github.com/zampolit73/Misdeal/actions/runs/47268946578) passed steps 1–31 (including import, full GUT, native saves and release visual/animation matrices). Step 32 failed on premature SAVE preload in travel_capture and posthouse_route_smoke, followed by a stale V4 panorama reaction assertion in live V5 Posthouse (timeout 124). Batch 03 was skipped; no new V5 Batch 03 stills exist. Follow-up: defer SAVE loading in the seven affected/similar drivers, inspect actual Final V5 Posthouse reaction and preserve legacy launch check in its direct capture; inspect the actual Road V5 Ranger handoff while retaining the old bridge geometry check in a separate direct view. Explicitly fail Travel steps on matching error logs (standalone `! grep` is exempt from Bash errexit). Run Batch 03 independently of a preceding failure after successful import; earlier failures still fail the job. Static source review only on this revision; Godot unavailable in this chat runtime. All existing scenarios/price, progression and save checks retained; no runtime game code/art changed. Native rerun and frame review pending.

## Travel Batch 03 — V5 QA repair · 2026-12-04

- Fix outdated V4 field assertions in the live V5 event-route driver; retain the original 288 V4 geometry samples separately, and check 576 actual V5 samples over the same 72 real decisions, unchanged economy, saves, repeated input and Table navigation. Defer save-service load until autoload registration. Final local Godot 4.7.2 72/72, exit 0; 98/98 provenance and 21/21 selector tests. Native CI now requires 360 exact-size stills (216 original times plus 144 after handoff); actual native result pending. No production or art changes. [Evidence](docs/TRAVEL_BATCH03_REVIEW.md).

## Last Rite native verification · 2026-12-04

- Verified actual corrected B render on `8aa5109`: 4/4 real native wins, 54/54 diagnostic matrix, 32 original keyframes, 727 silent motion frames, 124 warning and 88 revival samples clear of HP/name rectangles; 1,314 matching native state rows. Original art and gameplay unchanged. Separate Travel Batch 03 gate still fails; human full-rate motion/audio pending.

## Last Rite readability · 2026-12-04

- Actual approved-B native baseline: four real wins, 32 PNGs, 727 motion frames, four warnings/revivals. At 1× the old red rite glyph crossed priest HP; replace with compact readable warning using existing combat-caption lanes and authentic reminder clock. Only successful pallbearer revival emits a normal transient. Art B, mechanics, timing and audio unchanged.
- Four final logic-only cases: 124 warning / 88 revival samples with no caption intersections; 1218 aligned combat rows identical to native baseline. Matrix 54/54 unchanged; targeted Last Rite 7/7, full GUT 481/481 (103440 assertions). Revised native graphics pending. Smart QA was red at unrelated legacy Travel Batch 03 role_ids assertion.

## Funeral Procession native QA capture · 2026-12-04

- F5 CI on `fc2d88f` green: all three actual checkpoint paths (201/201 native, 66 1280×720 frames, 378/378 II), Knight 29011 after two retained real defeats. Court D262/D263/D265/D267 green.
- Fix D151 legacy diagnostic membership/target assertion; opt-in CLI exit for the unchanged 54-case matrix. Local 54/54, warnings 55, revives 43, furies 8. Add targeted ordinary F6 B capture: solo/trio × both authored formations, genuine combat and Last Rite. Four local logic-only cases all won with one revival each; native PNG/motion/telemetry CI pending. No gameplay, art or balance changes.

## Native campaign and Court QA follow-up · 2026-12-04

- Actual native CI on `7ae8007`: Ranger solo and Mage duo passed 134/134 actual-input checks, 44 native frames, 252/252 full Act II checks. Knight 29004 genuinely lost XIII; all eight fresh local attempts recorded, three alternative I winners also passed II (378/378). Checkpoint lane now permits bounded clean-profile Knight alternatives only after actual terminal defeat; no balance or game-state injection.
- Correct stale Court D263/D265 archive guards and D262/D268 preparation visibility checks for the already released D273 route and current compact/full Combat Planning. Local 6/6 startup, 54/54 Court combats, 54/54 Black Lantern combats and D273 real route passed; CI rerun pending. No production art, gameplay, saves or balance changes.

## F5 campaign native QA follow-up · 2026-12-04

- Fresh current-runtime natural campaigns: Knight duo, Ranger solo, Mage trio all cleared both acts and City; Act II 378/378. Add a narrowly triggered native CI matrix using existing real Act I / graphical checkpoint / natural Act II runners. Per-case frames, check ledger and logs retained; no gameplay changes. Actual graphical results recorded in follow-up above.

## Art Correction 8.5 — user-selected B promotion · 2026-12-04

- User chose B (cathedral mourning gates): use the exact unchanged 1280×720 WebP only for `funeral_procession`. Preserve `graveyard` arena classification, D151 card, Last Rite, actors, formations, bounds, rules, audio and save state. B static without the shared A mask; C QA-only. A retains original mask in comparison, Graveyard Ambush and Bone Shepherd. Grave Bell B and Last Bell unchanged.
- F6 `art85` remains reversible, B starts by default. Post-promotion GUT 479/479 (103423 assertions), full QA routes 1475/1475, license inventory 758/758 (eight legacy warnings). Native visual review pending.

## Art Correction 8.5 · 2026-12-04

- Prepare two original bell-free Funeral Procession story arena candidates: B cathedral mourning gates and C mausoleum arcade, 1280×720 WebP, from exact shared graveyard and approved D151 card. Originals and prompts retained. F6 `art85` A/B/C comparison in the actual Last Rite encounter; B/C static, A restores existing mask. No production or gameplay changes; user selection and native visual review pending.
- Full GUT 479/479 (103411 assertions), targeted 19/19, QA Hub routes 1475/1475 (Act I 393/393), 431 catalog entries, license inventory 758/758 (eight existing warnings). [Source comparison and verification](docs/qa/anti_slop_art_correction/FUNERAL_PROCESSION_ARENA.md).

## Art Correction 8.4 — QA follow-up · 2026-12-04

- Post-promotion [Actions run 47191638141](https://github.com/zampolit73/Misdeal/actions/runs/47191638141): full GUT 478/478 (103293 assertions); separate-process save capture failed compiling RunMenu before RunState registration. Load save/memory scripts in the deferred capture entry point, following QA Hub's established pattern. No production save, gameplay, art or gate changes.
- Local Godot 4.7.2 reproduced the compile error; after the fix all three headless replay modes passed (write, separate-process read/Continue and New Game reset), with framebuffer capture substituted only in the local replay. Existing native capture workflow is unchanged and re-verification is pending.

## Art Correction 8.4 · 2026-12-03

- Create original Grave Bell B/C story arena candidates from the approved D354 card and shared graveyard reference. User selected B (cemetery belfry); its exact 1280×720 WebP is now live only for `grave_bell`. The original shared A remains for other graveyard encounters; Last Bell stays separate.
- B is static and does not inherit the old graveyard living mask. F6 `art84` retains reversible A/B/C comparison; C remains QA-only. Arena ID, combat bounds, formations, units, HP, objective, timing, sound and player saves are unchanged.
- Pre-promotion baseline: targeted GUT 13/13, full GUT 478/478 (103283 assertions), full QA routes 1459/1459 (Act I 377/377), F6 catalog 430, license inventory 752/752 with eight legacy warnings. Promotion-specific regression added; post-promotion CI and native scale/readability review pending. [Source receipt and evidence](docs/qa/anti_slop_art_correction/GRAVE_BELL_ARENA.md).

## Art Correction 8.3 · 2026-12-03

- Correct four Act I events using 15 exact approved Travel-source contextual detail crops, including Echo Crypt conditional art. No new generation, no changes to costs, effects, randomized outcomes, source illustrations or actual offered relic/skill art.
- F6 `art83` exposes four isolated Echo Crypt states; normal event and player save behavior unchanged.
- Export verification 15/15; targeted event GUT 20/20; full GUT 476/476 before final QA-only selector and final selector GUT 3/3; final QA Hub routes 1446/1446; license inventory 746/746, eight existing warnings. Native visual review still open. [Evidence](docs/qa/anti_slop_art_correction/CONTEXTUAL_CHOICES.md).

## Art Correction 8.2 · 2026-12-03

- Apply user-approved A/A/B Knight development art: exact 608×388 lossless V3 exports from the existing board. Closed helmet, red cloak and canonical D412/D413 identity. Shared catalog selects V3 for three Knight skills, V2 fallback retained; six Ranger/Mage images and all upgrade mechanics unchanged.
- Source contact sheet, crop coordinates, hashes and real reward/shop/Well regressions. Targeted 16/16, full GUT 472/472 (103045 assertions), full QA Hub routes 1444/1444, license inventory 730/730 with 8 legacy warnings. Native visual review remains open. [Evidence](docs/qa/anti_slop_art_correction/KNIGHT_PROMOTION.md).

## Art Correction 8.1 · 2026-12-03

- Promote user-accepted exact laboratory B only in the ordinary Defiled Laboratory encounter. Arena ID, geometry, units, hazards, controls and other crypts unchanged. No legacy crypt living mask on B. Keep G A/B in actual F6 battle.
- Prepare source-only A/B options for three Knight development illustrations, aligned with canonical D412/D413 identity; D168 selection pending, all existing V2 card mappings and mechanics unchanged.
- GUT 469/469 (102988 assertions); full QA Hub routes 1444/1444 before final QA-only pause/end guard; final targeted 5/5 (152 assertions). [Evidence and limits](docs/qa/anti_slop_art_correction/LAB_PROMOTION.md).

## Art Correction 8.0 · 2026-12-03

- Correct six Act I decision-art mappings that showed bridge imagery in unrelated scenes; reuse D342/D343/D345 and existing Wizard Tithe refusal outcome. Restrict bridge texture to bridge-specific use. Original cards, costs, mechanics and II untouched.
- Add original Defiled Laboratory backdrop candidate B to a dedicated F6 actual-battle route, G compares crypt A and B; disable mismatched crypt animated mask on B, restore on A. Candidate remains QA only.
- Record source, prompt, registry hashes and source comparison; GUT 469/469, full QA Hub route smoke 1442/1442 (Act I-only 360/360). [Evidence and limits](docs/qa/anti_slop_art_correction/README.md).

## Art & Visual Consistency 7.0 · 2026-12-03

- Review active native card/choice/relic/development catalogs and 44 battle routes, 39 ×25 pose cels and 44 Travel stills; document actual coverage and P1–P3 queue.
- Correct legacy empty-cache/development atlas regions and gold-only cache copy; defer notices over event/embedded road card and table modal. Approved assets and gameplay untouched.
- Final GUT 464/464; [scope, evidence references and capture scripts](docs/qa/anti_slop_art_consistency/README.md).

## Demo Readiness 6.0 · 2026-12-03

- Verified three natural automated two-act victories for Knight/Ranger, solo Ranger and Mage/Ranger/Knight with 378/378 continuation checks; retain four defeated Act I attempts. Native actual input from real Ranger victory through comic, event, Travel, fight and Main/Continue: 67/67 and 22 native stills.
- Player-facing comic no longer displays QA diagnostic copy; recap frames fit approved illustrations without letterboxing or stretch. Original timeline, game state and source art unchanged.
- Corrected outdated no-relic Last Deal smoke fixture (368/369 → 373/373), campaign handoff 715/715, comic 217/217, full GUT 461/461. Added reproducible native path harness and evidence. [Report](docs/qa/anti_slop_demo_readiness/README.md).

## Combat Audio & Immersion 5.0 · 2026-12-03

- Protect high-priority audio with lowest-eligible-first voice replacement; only meaningful visible skeletal WALK accumulates step distance. Separate Gart's human attack, phase and death cues from the Warden palette with existing audio files.
- Four matched native stereo captures, 43.5 seconds each: 5 → 0 HIT-step requests, all 7746 actor records identical. GUT 461/461, Combat Readability 233/233. No new samples, music, ambient loops, gameplay or pilot rollout. Human mix and remaining surfaces still need review. [Evidence](docs/qa/anti_slop_combat_audio/README.md).

## Combat Physicality 4.0 · 2026-12-03

- Ground approved authored HIT transforms and interrupt stale ATTACK presentation tweens without changing actual strike resolution; fresh strikes discard stale recoil.
- Keep Jack’s painted proportions and colors during bite, recoil and death. Show complete six-cel hero/pet death before fade; dead units no longer show active floor rings.
- Five matched native fixtures, 804 frames per variant: 34/318 → 0/318 nominal ground departures, 74/77 → 0/77 Jack warped transforms, 5170 identical gameplay state records. Full GUT 458/458; no art, balance, layering or QA-only melee pilot changes. [Evidence](docs/qa/anti_slop_combat_physicality/README.md).

## Combat Animation & Impact 3.0 · 2026-12-03

- Transient damage, heal and status labels use measured stable lanes after persistent captions; dark outline and unchanged semantic colors. Suppress zero-loss wound cues and show positive sub-rounding damage/healing without a false zero.
- Four matched native battle routes, 643 frames per version: 244 → 1 readout intersections, 6316 identical paired HP/position/phase rows. No art, balance, authored animation mappings or QA-only melee rollout changed. [Evidence](docs/qa/anti_slop_combat_impact/README.md).

## Combat & Boss Polish 2.0 · 2026-12-03

- Walk sprites follow meaningful actual displacement, including archer retreat. Actual contact aims before feedback; preserve the side through the active strike/recoil. Legacy cadence remains when moving; stationary hysteresis stops cycling.
- Boss phase II uses the persistent HUD; no redundant arena/rage text. Both boss HP bars indicate the authentic enrage threshold; Gart uses a wider bronze-edged bar and gold name without changing his human scale.
- Reproducible native 15 fps capture from 30 fps simulation: four F6 routes, 100/2964 → 0/2964 reverse-walk samples and 6316 identical paired actor-state rows. No balance/art/audio asset change. [Evidence](docs/qa/anti_slop_combat_motion/README.md).

## Anti-Slop Technical Polish 1.0 · 2026-12-03

- F6 Act II Travel runs the real chosen event outcome, including conditional outcomes; verified 63/63 and 1434/1434 route checks.
- Replaced obstructive decision/reward card tooltips with explicit non-committing readers and accessible copy. Deferred achievement notices during combat, rewards and cinematics.
- Separated crowded battle readouts, added diamond/square team markers, and improved Travel title contrast. No approved art, battle rules, stats or audio assets changed.
- Added regression coverage and recorded native capture scope, remaining motion/audio/art reviews and technical limitations. [Evidence](docs/qa/anti_slop_technical/README.md).

## Developer Tools & CI Optimization 1.0 · 2026-12-03

- Documented 33 workflows and 325 developer tools with their scene, script, docs and CI relationships.
- Shared the pinned Linux Godot installer across 21 workflows. Removed false Release selection for Travel and arena Markdown reports while retaining the runtime checks and workflow contracts. [CI comparison and open failures](docs/CI_AUTOMATION.md).

## Documentation Optimization 1.0 · 2026-12-03

- Shortened onboarding, defined the owning document for each kind of information, and set the next session to native demo-readiness QA.
- Moved the previous core documents and full changelog into the [dated archive](docs/archive/2026-12-03-documentation-optimization/SNAPSHOT.md). Preserved decision IDs, detailed results, old handoffs and their provenance.

## Latest gameplay checkpoint · 2026-12-03

- Both acts use accepted local ranged feedback. F6 retains original comparison and QA-only melee/market pilots.
- Arena staging and Convoy road refined, Blood Ledger tabletop receipt replaced by a short counter cue, Physical Cards C reached 1.7.
- Relic catalog expanded to 25, with build previews and committed acquisition receipts. Usurer's Key ordinary acquisition stops after VIII while owned items and VIII shop stock remain valid.
- The live campaign supports I → II and exact continuation via v4 after landing. [Current state and evidence](docs/PROJECT_STATE.md).

[Full previous changelog](docs/archive/2026-12-03-documentation-optimization/CHANGELOG.md) · [Older snapshots and decision lookup](docs/archive/README.md).
