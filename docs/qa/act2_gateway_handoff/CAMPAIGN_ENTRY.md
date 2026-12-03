# Act I → Act II · real completed checkpoint, isolated F6

> This records the isolated preview milestone. The live transition and Continue are covered by [Campaign Save V4](CAMPAIGN_SAVE_V4.md).

User approved one continuous run: preserve party, HP (no free heal), gold,
artifacts, upgrades and choices; start a fresh I–XII + XIII Fate Spread.
No changes to production RunEnd, schema 3, real slot or profile writes.

## Native review

1. Pull main. Win Act I normally (12 resolved cards + Bone Warden XIII), finish
   the reward screen and reach the normal victory screen. An older valid
   completed slot with known HP may also be used.
2. Close the game. Open `scenes/dev/act2_campaign_handoff_preview.tscn` and F6.
   It reads `user://current_run.json` through the existing private reader.
   Missing, unfinished, corrupt, failed, inconsistent or unknown-health saves
   show a rejection; the source is never replaced or substituted with a fixture.
3. View the existing five-panel comic. Esc goes to the landing (also arrows,
   P pause, R replay); wait for the last panel or pause on it. The real summary
   and HP are shown. Click **НА ЮЖНУЮ ДОРОГУ**. The button is available on the
   settled final frame only and cannot execute twice.
4. Compare actual protagonist/party, gold and HP with the victory summary.
   The exact first Southern Road deal opens at I, not XII; the road journal
   initially has zero entries. Choose an event, see its exact film, then
   progress to battle. Heroes start at their actual inherited HP and build stats;
   recruited Jack remains a pet, never a fourth hero.
5. This is an in-memory development continuation: close the F6 window to
   discard test progress. The original completed Act I save remains intact.
   F5 still behaves exactly as before. Production Continue/resume for II is
   the next separate implementation stage.

## Contract

- `act2_campaign_entry.gd` uses the existing validated readonly handoff,
  checks every saved role's finite positive HP against the effective build,
  preserves the entire Act I checkpoint separately and produces a deep copied
  state. Never call `reset_run`, choose a replacement protagonist, grant 40
  gold or heal when entering II. Historical health absent from schema 1 is
  rejected rather than guessed. Missing run UID and pending Last Deal are
  rejected.
- Preserve all fields except explicit `ACT_LOCAL`: prior party/fates, scars,
  Jack and other event outcomes, castle facts, gold, effective build/style/oath,
  last-deal paid penalty and used flag, hold-used flag, pending next-battle
  sacrifice/defiance and historical counts. Existing memory run UID preserved
  in the isolated instance; no real memory/archive profile loading or writing.
- Old resolved/rejected/offered IDs, Act I-only milestone/upgrade claim slots,
  encounter state, held card, mark and pending old dealer context live in
  the archived source. New Act II route owns history, offers, boss and debt;
  `RunState.cards_resolved` stays at zero in the development deck, avoiding
  reuse of the Act I dealer. The original Act I battle count is retained
  (cross-act aggregate/history UI belongs to the future save integration).
- An outstanding Act I wizard debt remains a separate flag and +25% enemy
  danger. At the first positive normal Act II combat reward the existing
  multiplier doubles gross, clears the old debt, then the ordinary new
  numeric road debt is repaid. This is an explicit bridge interpretation
  of the existing run-wide wager contract, not new standalone II scaling.
  Card-specific Act I marks expire with the old card; unspent next-battle
  orders remain available. The isolated battle host does not grant a fresh
  Last Deal; production action wiring and oath effects on new act-specific
  content need their own review.
- New F6 uses an existing comic, exact accepted deck, arenas, films and
  epilogue. Both original standalone F6 scenes remain unchanged in behavior.
  There is no scene routing or save schema change in production.

## Automated evidence (Godot 4.7.2)

```sh
godot --headless --path . --script scripts/dev/act2_campaign_handoff_smoke.gd
godot --headless --path . --script scripts/dev/act2_gateway_handoff_smoke.gd
godot --headless --path . --script scripts/dev/act2_travel_batch8_deck_smoke.gd
godot --headless --path . --script scripts/dev/act2_southern_road_deck_smoke.gd
```

- Campaign handoff **709/709**, 7 rosters: actual completion methods for
  twelve resolutions and XIII in controlled fixtures, actual writer/reader
  round trip on isolated QA files, exact inherited and reset fields, exact
  effective stats and raw HP, current run UID, first offer and actual choice
  and film, archive and persisted bytes unchanged. Three authored native
  battle fixtures check actual spawned wounded units, stats, Jack, pending
  orders and debt; victory controlled by real death signals (not natural Act I
  and II combined combat). Invalid/missing health and invalid completion
  rejected, including absent/corrupt file and non-isolated save path. No real profile path enabled.
- Previous gateway **193/193**, no errors after fixing premature test
  preloads of RunState-dependent scripts (no live code change).
- Batch 8 deck **466/466** and ordinary full natural Act II route **3157/3157**,
  XIII Ranger 20.125 HP (unchanged).
- Native graphical F6 interaction and inherited full-route balance have not
  yet been accepted. Do not claim live campaign or resume support.
