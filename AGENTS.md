# Misdeal — development guide

## Start here

**DARK FORGE 2.0.** Follow the current user request and its conversation topic first. Check the latest [main](https://github.com/zampolit73/Misdeal), [Handoff](docs/HANDOFF.md) and [Project State](docs/PROJECT_STATE.md). Use [the queue](docs/forge/board.json) and [dispatcher guide](docs/forge/README.md) for shared work. Run `python3 tools/dark_forge/forge.py next --stream STREAM` for a known topic or use the known task ID. Only when no topic is available use the queue focus. Never infer a new assignment from a historical entry. Do not resume Q08 or publish a build without explicit owner direction.

Use the checked implementation for technical state and owner decisions for design and art. Review the relevant [Concept](docs/CONCEPT.md), [Roadmap](docs/ROADMAP.md), [Decisions](docs/DECISIONS.md) and [index](docs/INDEX.md). Verify connected GitHub tools before asking for files. [Reference Gap Closure](docs/qa/REFERENCE_GAP_CLOSURE_HANDOFF.md) supplies historical typography evidence only. Do not restart research from it.

For parallel or multi-session edits, publish the reservation against current main before writing, one session per path. If a claim fails, reload and choose only within scope. No forced updates. Preserve the evidence and revision of each check. Use a lightweight direct path for single-session edits, respecting existing reservations. Keep all coordination metadata out of runtime.

## Work on Misdeal

- Godot 4.7.x, typed GDScript, small data-driven changes using scenes and Resources. Prioritize the playable vertical slice. Fundamental design, C#/.NET, frameworks and new dependencies require user approval.
- Inspect the current code before fixing a bug. Preserve working progression, combat and approved visuals. Follow the design rules in [Decisions](docs/DECISIONS.md), including D143, D167, D168, D238 and per-screen DS3 migration. Read the [design system](docs/DESIGN_SYSTEM.md) and [asset registry](docs/VISUAL_ASSET_REGISTRY.md) for visual work.
- Use Russian for collaboration and applicable game UI, English for code and file, node, class and resource names. Apply relevant DARK FORGE skills from the project sources when available.
- Submit authorized changes through GitHub in meaningful commits. Replace the relevant summary in Project State after significant work, put next actions in the queue, record dated history in Changelog, change Roadmap for priorities and Decisions for approvals. Keep Handoff short and stable. Keep dated records in the [archive](docs/archive/README.md). Give the user the specific Godot check when one is needed.
- Report static, headless, native and player evidence by revision and scope. Use [F6 QA Hub](docs/QA_HUB.md) for isolated checks and F5 for the live campaign.

## Repository safeguards

- [License Compliance 1.0](docs/LICENSE_POLICY.md) applies to every role. Verify rights, pinned origin and exact file provenance, including original/generated art. Register imports and notices with the change. Run `python scripts/dev/check_licenses.py --inventory` for affected inputs and `--release` before distribution. A failing release gate blocks publication.
- Keep Godot `*.import`, `*.gd.uid` and `*.gdshader.uid` metadata and intentional text-backed art. Ignore the transient `.godot/` cache. Preserve user changes and authored resources. Use the read-only default of the [local Git hygiene tool](docs/LOCAL_GIT_HYGIENE.md) for inspection.
- For pixel VFX, start with the repo [VFX skill](.agents/skills/misdeal-vfx/SKILL.md) and [PixelFX workflow](docs/PIXELFX_WORKFLOW.md). Preserve approved assets and actual combat timing. Preview in F6 before proposing rollout.

`scripts/` contains logic, `scenes/` Godot scenes, `resources/` game data, and `assets/` runtime and source art.
