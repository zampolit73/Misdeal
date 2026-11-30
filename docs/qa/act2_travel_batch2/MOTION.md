# Travel II batch 2 — layered motion candidate

**Not a finished film.** The existing storyboard F6 is unchanged. This candidate provides a deterministic timeline and a required-file manifest for all nine real outcomes. It is not referenced by the live deck. Art paths are intentionally unpopulated until authored layers are available. `configure_event` returns false and exposes `missing_assets` instead of drawing a card with duplicated NPCs.

- Bed: actual helper poses, cart/blanket movement, separate payment and treatment kit.
- Mill: distinct repair with/without iron, separate gear/stone/flour animation only after repair; buy/pass never restart it.
- Smokehouse: individual fish transfer, rope release, per-hero boarding and a shared boat displacement; passengers idle, not walk while sailing. Hull foreground is a separate layer.

Required files and preliminary positions are in `resources/travel/act2/batch2_motion.json`. All PNG/WebP layers must be isolated, trimmed and transparent except the clean 1280×720 plate. Gear uses a center anchor; other objects use their bottom center. NPC pose heights are preliminary and require actual art calibration. The boat deck and hull must be calibrated together. Hero movement uses the existing right-facing side assets; the fixed road-side approach is mirrored only by horizontal velocity. No shared hero assets or batch 1 changed.

Runtime has not been executed: Godot is unavailable. The generated bed background is an unregistered local candidate; it has not been added to the repository. A second generation returned an unrelated progress poster and was discarded; no claimed test figures or commit shown in it are valid. No asset license records changed because no asset was imported.

Next: author each exact plate and transparent layer against the approved card, review alignment and source/rights, register SHA-256, run inventory, run native/headless with actual layers for all nine outcomes and seven party combinations, then connect the candidate to an F6 player and only after verification to the full deck.
