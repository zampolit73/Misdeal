# Q06 — Character & Relic Quality

2026-12-10. Base: `1bac3993b14f7206a79f2dc2a9462ef00196439d`.

## Q06a — missing Southern Road bestiary identities

Confirmed by reading production paths: the Act II human roles have real combat frames, but the archive whitelist and bestiary roster omit them; the battle archive gate also requires an Act I active card. Candidate: register the 11 existing human identities after actual live combat starts (including spawned enemies), with the existing production campaign callback as the Act II discriminator. The isolated F6 review is not a production campaign. Append the cohort only after its first encounter, like Armory/Kennels; undiscovered names/art remain hidden. Preserve the original 26-entry Act I achievement denominator and old profiles. No retrospective unlocks. Gart's description uses the authored enrage threshold.

Existing canonical art is reused without modification. Candidate tests cover persistence, hidden names, the legacy denominator, and actual portraits for all 11 roles. Native capture uses controlled archive profiles, not a completed Act II playthrough. A live production route remains a separate verification gate. Do not promote until evidence is reviewed.

## Priorities

1. Q06a — bestiary identity coverage and real native capture (candidate).
2. Q06b — inspect actual hero class cards, dossier and battle frames for identity/prop consistency at gameplay scale; retain approved D412/D413.
3. Q06c — inspect Act II enemies, boss and event actors in context; focus on human silhouettes, contact and proportional scale, not a global repaint.
4. Q06d — inspect all 25 canonical Relic Art V2 icons in actual screens, including merchant, collection and loot. Both repository contact sheets reviewed: distinct physical silhouettes and coherent materials; no demonstrated reason to replace them wholesale. Q05 native loot is representative only.

Reference inputs: DARK FORGE [integration handoff](https://docs.google.com/document/d/123lgXdE2tUkPMYrdosGlP_WJpLFbLzZCWTN_cyVnAgg/edit) and [08-C1 heroes/silhouettes](https://docs.google.com/document/d/1HfyCGrb06FXG_Zyj8xH3fN6e_0u0uy-rtPnlYSjlnVo/edit). H8 reference visuals were not independently verified: use criteria, not alleged visual proof. The repository's D412, D420, Relic Art V2 and approved reference locks take precedence. Material art replacement requires A/B/C and approval. No balance, encounter, D381 or Fate changes.

## Q06a retry

Run [48509787506](https://github.com/zampolit73/Misdeal/actions/runs/48509787506) FAILED: native command-line SceneTree preloads compiled archive/RunState/SoundDirector dependencies before autoload registration; then missing tabs and timeout 124. No frames or acceptance. Editor import had completed. Replace QA runner preloads with deferred dynamic load, guard tab initialization, require native display; runtime candidate unchanged. Add targeted real GUT and actual Act II campaign entry/start smoke using the existing production host and a controlled completed Act I checkpoint (not a full run). Check no discoveries during preparation, exact live enemy IDs at combat start, archive reload. Q05 full regression 48508745209 cancelled during GUT; not a pass.

Retry workflow 48510859698 rejected invalid YAML before job execution: regex end-of-line marker expanded during text replacement. Reconstructed workflow by literal insertion; no production source changed.
